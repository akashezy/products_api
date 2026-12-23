pipeline {
    agent any
    
    tools{
        maven "Maven-3.9.9"
    }    

    stages {
        stage('Git Clone') {
            steps {
               git branch: 'main', url: 'https://github.com/akashezy/products_api.git'
            }
        }
        stage('Maven Build'){
            steps{
             sh 'mvn clean package'
            }
        }
        stage('Docker Image'){
            steps{
             sh 'docker build -t akashezy/products_api .'
            }
        }
        stage('Docker Image push') {
    steps {
        withCredentials([
            string(
                credentialsId: 'docker_pwd',
                variable: 'DOCKER_TOKEN'
            )
        ]) {
            sh '''
                set +x
                printf '%s' "$DOCKER_TOKEN" |
                    docker login --username akashezy --password-stdin
                docker push akashezy/products_api
                docker logout >/dev/null 2>&1 || true
            '''
        }
    }
}
        stage('k8s deployment'){
            steps{
             sh 'kubectl apply -f Deployment.yml'
            }
        }        
    }
}
