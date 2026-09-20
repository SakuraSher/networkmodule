locals{
    ecs_service = [
        {
            name = "backend"
            image = "ecr"
            port_name = "backend"
            port_number = "8080"
            family = "backend"
            required_count = 1
            alb = "no"
            network = "awsvpc"
            capabilities = ["Fargate"]
            container_name = "backend"
            memory = "1024"
            cpu = "512"
            environment = {
                ALLOWED_ORIGINS = "http://frontend.devopsdozo:80,https://theopsengineer.in:80"
            }
            

        },
        {
            name = "frontend"
            image = "ecr"
            port_name = "frontend"
            port_number = "8080"
            family = "frontend"
            required_count = 1
            alb = "yes"
            network = "awsvpc"
            capabilities = ["Fargate"]
            container_name = "frontend"
            memory = "1024"
            cpu = "512"
            environment = {
                ALLOWED_ORIGINS = "http://backend.devopsdozo:8080"
            }

            
        }

    ]
        services = { for service in ecs_service : service["name"] => service}
    }
