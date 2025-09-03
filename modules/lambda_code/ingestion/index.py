import json
import boto3
import os
from datetime import datetime
import uuid

s3 = boto3.client('s3')
glue = boto3.client('glue')
lakeformation = boto3.client('lakeformation')
cognito = boto3.client('cognito-idp')

def handler(event, context):
    try:
        print("=== Início da execução da Lambda ===")
        print(f"Evento recebido: {json.dumps(event)}")
        print(f"Contexto: {context}")

        # Verificar autenticação via Cognito
        user_id = event['requestContext']['authorizer']['claims']['sub']
        user_email = event['requestContext']['authorizer']['claims']['email']
        print(f"Usuário autenticado: ID={user_id}, Email={user_email}")

        user_groups = get_user_groups(user_id)
        print(f"Grupos do usuário: {user_groups}")
        
        # Extrair parâmetros do path
        domain = event['pathParameters']['domain']
        table_name = event['pathParameters']['table']
        print(f"Parâmetros extraídos: domain={domain}, table_name={table_name}")
        
        # Verificar se o usuário pertence ao grupo do domínio
        required_group = "admins"  # ou f"data-{domain}-users-{os.environ['ENVIRONMENT']}"
        print(f"Grupo requerido: {required_group}")
        if required_group not in user_groups:
            print("Acesso negado: usuário não pertence ao grupo requerido.")
            return {
                'statusCode': 403,
                'headers': {
                    'Content-Type': 'application/json',
                    'Access-Control-Allow-Origin': '*'
                },
                'body': json.dumps({
                    'error': 'Acesso negado. Você não tem permissão para ingerir dados neste domínio.'
                })
            }
        
        # Parse do corpo da requisição
        print(f"Corpo recebido: {event['body']}")
        body = json.loads(event['body'])
        data = body.get('data', '')
        file_format = body.get('format', 'json')
        print(f"Formato do arquivo: {file_format}, Dados: {data}")
        
        # Gerar caminho com partições automáticas
        current_date = datetime.now()
        year = current_date.strftime('%Y')
        month = current_date.strftime('%m')
        day = current_date.strftime('%d')
        hour = current_date.strftime('%H')
        print(f"Partições: year={year}, month={month}, day={day}, hour={hour}")
        
        # Gerar nome único para o arquivo
        file_id = str(uuid.uuid4())
        file_extension = 'json' if file_format == 'json' else 'csv'
        s3_key = f"{domain}/{table_name}/year={year}/month={month}/day={day}/hour={hour}/{file_id}.{file_extension}"
        print(f"S3 Key gerada: {s3_key}")
        
        # Fazer upload para o S3
        target_bucket = os.environ['TARGET_BUCKET']
        print(f"Bucket de destino: {target_bucket}")
        
        if file_format == 'csv':
            print("Enviando arquivo CSV para o S3...")
            s3.put_object(
                Bucket=target_bucket,
                Key=s3_key,
                Body=data,
                ContentType='text/csv'
            )
        else:
            print("Enviando arquivo JSON para o S3...")
            s3.put_object(
                Bucket=target_bucket,
                Key=s3_key,
                Body=json.dumps(data),
                ContentType='application/json'
            )
        print("Upload para o S3 concluído.")
        
        # Atualizar tabela no Glue
        database_name = os.environ['GLUE_DATABASE']
        print(f"Verificando/atualizando tabela no Glue: {database_name}.{table_name}")
        ensure_table_exists(database_name, table_name, domain, f"s3://{target_bucket}/{domain}/{table_name}/")
        
        # Conceder permissões no Lake Formation
        print("Concedendo permissões no Lake Formation...")
        grant_lakeformation_permissions(database_name, table_name, domain)
        
        print("=== Execução concluída com sucesso ===")
        return {
            'statusCode': 200,
            'headers': {
                'Content-Type': 'application/json',
                'Access-Control-Allow-Origin': '*'
            },
            'body': json.dumps({
                'message': 'Dados ingeridos com sucesso',
                's3_location': f"s3://{target_bucket}/{s3_key}",
                'domain': domain,
                'table': table_name
            })
        }
        
    except Exception as e:
        print(f"Erro no processamento: {str(e)}")
        return {
            'statusCode': 500,
            'headers': {
                'Content-Type': 'application/json',
                'Access-Control-Allow-Origin': '*'
            },
            'body': json.dumps({
                'error': 'Erro no processamento dos dados',
                'details': str(e)
            })
        }

def get_user_groups(user_id):
    user_pool_id = os.environ['USER_POOL_ID']
    print(f"Obtendo grupos do usuário {user_id} no pool {user_pool_id}")
    try:
        response = cognito.admin_list_groups_for_user(
            UserPoolId=user_pool_id,
            Username=user_id
        )
        print(f"Resposta do Cognito: {response}")
        return [group['GroupName'] for group in response['Groups']]
    except Exception as e:
        print(f"Erro ao obter grupos do usuário: {str(e)}")
        return []

def ensure_table_exists(database_name, table_name, domain, location):
    print(f"Checando existência da tabela {table_name} no banco {database_name}")
    try:
        glue.get_table(DatabaseName=database_name, Name=table_name)
        print(f"Tabela {table_name} já existe no banco {database_name}")
    except glue.exceptions.EntityNotFoundException:
        print(f"Tabela {table_name} não encontrada. Criando nova tabela...")
        create_glue_table(database_name, table_name, domain, location)

def create_glue_table(database_name, table_name, domain, location):
    print(f"Criando tabela {table_name} no Glue com localização {location}")
    try:
        table_input = {
            'Name': table_name,
            'StorageDescriptor': {
                'Location': location,
                'InputFormat': 'org.apache.hadoop.mapred.TextInputFormat',
                'OutputFormat': 'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat',
                'SerdeInfo': {
                    'SerializationLibrary': 'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe',
                    'Parameters': {
                        'serialization.format': '1',
                        'field.delim': ','
                    }
                },
                'Columns': [
                    {'Name': 'raw_data', 'Type': 'string', 'Comment': 'Raw data content'}
                ]
            },
            'PartitionKeys': [
                {'Name': 'year', 'Type': 'string'},
                {'Name': 'month', 'Type': 'string'},
                {'Name': 'day', 'Type': 'string'},
                {'Name': 'hour', 'Type': 'string'}
            ],
            'TableType': 'EXTERNAL_TABLE',
            'Parameters': {
                'classification': 'csv',
                'skip.header.line.count': '1'
            }
        }
        
        glue.create_table(
            DatabaseName=database_name,
            TableInput=table_input
        )
        print(f"Tabela {table_name} criada com sucesso no banco {database_name}")
        
    except Exception as e:
        print(f"Erro ao criar tabela: {str(e)}")
        raise e

def grant_lakeformation_permissions(database_name, table_name, domain):
    print(f"Concedendo permissões no Lake Formation para {database_name}.{table_name}")
    try:
        group_name = f"data-{domain}-users-{os.environ['ENVIRONMENT']}"
        group_arn = f"arn:aws:iam::{os.environ['CATALOG_ID']}:group/{group_name}"
        print(f"Grupo alvo: {group_name}, ARN: {group_arn}")
        
        lakeformation.grant_permissions(
            Principal={
                'DataLakePrincipalIdentifier': group_arn
            },
            Resource={
                'Table': {
                    'DatabaseName': database_name,
                    'Name': table_name
                }
            },
            Permissions=['SELECT', 'DESCRIBE']
        )
        print(f"Permissões concedidas para o grupo {group_name} na tabela {table_name}")
        
    except Exception as e:
        print(f"Erro ao conceder permissões: {str(e)}")
        # Não falhar o processo completo se houver erro nas permissões
