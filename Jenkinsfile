pipeline {
    agent any

    environment {
    KUBECONFIG = '/var/lib/jenkins/.kube/config'
    }
    tools {
        maven 'Maven'
    }

    stages {
        stage('Git Clone') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/akashezy/products_api.git'
            }
        }

        stage('Initialize MySQL') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'mysql-db',
                        usernameVariable: 'DB_USER',
                        passwordVariable: 'DB_PASS'
                    )
                ]) {
                    sh '''
    set +x
    set -eu
    export MYSQL_PWD="$DB_PASS"

    mysql -h 172.31.6.154 -u "$DB_USER" < DB_Setup.sql

    unset MYSQL_PWD
'''
                }
            }
        }

        stage('Maven Build') {
            steps {
                sh 'mvn clean package'
            }
        }

        stage('Docker Image') {
            steps {
                sh 'docker build -t akashezy/products_api .'
            }
        }

        stage('Docker Image Push') {
            steps {
                withCredentials([
                    string(
                        credentialsId: 'docker_pwd',
                        variable: 'DOCKER_TOKEN'
                    )
                ]) {
                    sh '''
                        set +x
                        set -eu

                        printf '%s' "$DOCKER_TOKEN" |
                            docker login --username akashezy --password-stdin

                        trap 'docker logout >/dev/null 2>&1 || true' EXIT

                        docker push akashezy/products_api
                    '''
                }
            }
        }

        stage('Kubernetes Deployment') {
            steps {
                sh '''
                    kubectl apply -f Deployment.yml
                    kubectl rollout restart deployment/productsapideployment
                    kubectl rollout status deployment/productsapideployment --timeout=180s
                    kubectl get pods
                '''
            }
        }
    }
}
