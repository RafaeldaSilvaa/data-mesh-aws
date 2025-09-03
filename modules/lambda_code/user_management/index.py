import json
import boto3
import os

cognito = boto3.client('cognito-idp')

def handler(event, context):
    try:
        # Verificar se o usuário é administrador
        user_id = event['requestContext']['authorizer']['claims']['sub']
        if not is_user_admin(user_id):
            return {
                'statusCode': 403,
                'headers': {
                    'Content-Type': 'application/json',
                    'Access-Control-Allow-Origin': '*'
                },
                'body': json.dumps({
                    'error': 'Acesso negado. Apenas administradores podem gerenciar usuários.'
                })
            }
        
        http_method = event['httpMethod']
        path_params = event['pathParameters']
        domain = path_params['domain']
        username = path_params.get('username')
        
        user_pool_id = os.environ['USER_POOL_ID']
        group_name = f"data-{domain}-users-{os.environ['ENVIRONMENT']}"
        
        if http_method == 'POST':
            # Adicionar usuário ao grupo
            try:
                cognito.admin_add_user_to_group(
                    UserPoolId=user_pool_id,
                    Username=username,
                    GroupName=group_name
                )
                return {
                    'statusCode': 200,
                    'headers': {
                        'Content-Type': 'application/json',
                        'Access-Control-Allow-Origin': '*'
                    },
                    'body': json.dumps({'message': f'Usuário {username} adicionado ao grupo {group_name}'})
                }
            except Exception as e:
                return {
                    'statusCode': 500,
                    'headers': {
                        'Content-Type': 'application/json',
                        'Access-Control-Allow-Origin': '*'
                    },
                    'body': json.dumps({'error': str(e)})
                }
                
        elif http_method == 'DELETE':
            # Remover usuário do grupo
            try:
                cognito.admin_remove_user_from_group(
                    UserPoolId=user_pool_id,
                    Username=username,
                    GroupName=group_name
                )
                return {
                    'statusCode': 200,
                    'headers': {
                        'Content-Type': 'application/json',
                        'Access-Control-Allow-Origin': '*'
                    },
                    'body': json.dumps({'message': f'Usuário {username} removido do grupo {group_name}'})
                }
            except Exception as e:
                return {
                    'statusCode': 500,
                    'headers': {
                        'Content-Type': 'application/json',
                        'Access-Control-Allow-Origin': '*'
                    },
                    'body': json.dumps({'error': str(e)})
                }
        
        else:
            return {
                'statusCode': 405,
                'headers': {
                    'Content-Type': 'application/json',
                    'Access-Control-Allow-Origin': '*'
                },
                'body': json.dumps({'error': 'Método não permitido'})
            }
            
    except Exception as e:
        return {
            'statusCode': 500,
            'headers': {
                'Content-Type': 'application/json',
                'Access-Control-Allow-Origin': '*'
            },
            'body': json.dumps({'error': str(e)})
        }

def is_user_admin(user_id):
    user_pool_id = os.environ['USER_POOL_ID']
    
    try:
        user_groups = cognito.admin_list_groups_for_user(
            UserPoolId=user_pool_id,
            Username=user_id
        )
        
        admin_group_name = f"data-admin-{os.environ['ENVIRONMENT']}"
        return any(group['GroupName'] == admin_group_name for group in user_groups['Groups'])
    except Exception as e:
        print(f"Erro ao verificar grupos do usuário: {str(e)}")
        return False