pipeline {
    agent any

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

                        TABLE_COUNT=$(mysql -h 172.31.6.154 -u "$DB_USER" -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='akashezy_ecomm' AND table_name IN ('product', 'product_category');")

                        if [ "$TABLE_COUNT" -eq 0 ]; then
                            echo "Initializing MySQL database"
                            mysql -h 172.31.6.154 -u "$DB_USER" < DB_Setup.sql
                        elif [ "$TABLE_COUNT" -eq 2 ]; then
                            echo "Database tables already exist. Skipping initialization."
                        else
                            echo "Database initialization is incomplete."
                            exit 1
                        fi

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
