## Sucessfully Integrated Route53 and ACM

1. Terraform Apply

```bash
terraform plan
terraform validate
terraform apply
```

2. Change the Nameservers in Godaddy to the ones provided by Route53

- Head to Route53 and check the nameservers for your domain
  ![Route53_Nameservers](assets/route53/route53_aws_console.png)
- Now head to Godaddy and change the nameservers to the ones provided by Route53
  ![Godaddy_Nameservers](assets/route53/godaddy_ns_change.png)

3. Check whether the nameservers have been updated

```bash
dig NS <your domain>
```

4. After terraform apply, check the ACM certificate status

```bash
aws acm describe-certificate --certificate-arn <your certificate arn>
```

Also you can head to the `https://<your-domain>` to verify the project working and certificate status.
![Web Cert Status](assets/route53/valid_ssl_cert.png)
