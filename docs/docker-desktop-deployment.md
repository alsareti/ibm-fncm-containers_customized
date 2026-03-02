\# IBM FileNet 5.7 Deployment on Docker Desktop Kubernetes



Complete deployment guide for IBM FileNet Content Manager 5.7.0  

using Docker Desktop Kubernetes for local development and testing.



---



\# Table of Contents



1\. Architecture Overview  

2\. Environment Requirements  

3\. Active Directory Configuration  

4\. Oracle Database Configuration  

5\. Docker Desktop Setup  

6\. Namespace \& Registry Configuration  

7\. Operator Deployment  

8\. Running Prerequisites Script  

9\. Generate Deployment Artifacts  

10\. Validation \& Applying Resources  

11\. Deployment Verification  

12\. Accessing ACCE  

13\. Optional Ingress Configuration  

14\. Troubleshooting  

15\. Security Considerations  



---



\# 1. Architecture Overview



This deployment uses:



\- Docker Desktop Kubernetes (single-node cluster)

\- NGINX Ingress Controller

\- Oracle 19c Database

\- Microsoft Active Directory



\### Logical Flow



Browser  

↓  

Ingress (nginx)  

↓  

CPE / Navigator / CMIS / GraphQL / IER  

↓  

Oracle 19c  

↓  

Active Directory  



---



\# 2. Environment Requirements



| Component | Version |

|------------|----------|

| Docker Desktop | Latest |

| Kubernetes | Enabled |

| Python | 3.9+ |

| Git | Latest |

| Oracle DB | 19c |

| Active Directory | Windows Server |



---



\# 3. Active Directory Configuration



\## AD Environment



\- Domain: `ejaecm.local`

\- Domain Controller IP: `192.168.9.22`

\- LDAP Port: 389

\- Global Catalog Port: 3268



\### Required Users



| Purpose | DN |

|----------|-----|

| Admin | CN=p8admin,OU=FN\_Users,DC=ejaecm,DC=local |

| Bind User | CN=p8bind,OU=FN\_Users,DC=ejaecm,DC=local |



\### Required Group

CN=p8admins,OU=FN\_Users,DC=ejaecm,DC=local



Ensure:



\- Users are members of the group

\- Bind user has read permissions



---



\# 4. Oracle Database Configuration



\## Database Server



\- Host: `192.168.9.43`

\- Service Name: `ORCL`

\- Version: 19c



\## Required Schemas



| Purpose | Schema |

|----------|---------|

| GCD | FN570GCD |

| Object Store | FN570OS |

| Object Store 1 | FN570OS1 |

| Object Store 2 | FN570OS2 |



SQL scripts are located in:

./preparation



Grant required privileges before deployment.



---



\# 5. Docker Desktop Setup



\## Enable Kubernetes



Docker Desktop → Settings → Kubernetes → Enable



Verify cluster:



```bash

kubectl get nodes
Expected:



docker-desktop   Ready
6. Namespace \& Registry Configuration



Create namespace:



kubectl create namespace fn-57

kubectl config set-context --current --namespace=fn-57



Verify namespace:



kubectl config view --minify | findstr namespace

IBM Entitled Registry Secret



Create image pull secret:



kubectl create secret docker-registry ibm-entitlement-key \\

&nbsp; --docker-server=cp.icr.io \\

&nbsp; --docker-username=cp \\

&nbsp; --docker-password=<your-entitlement-key>

7\. Download Repository



Clone repository:



git clone https://github.com/ibm-ecm/ibm-fncm-containers.git

cd ibm-fncm-containers/scripts



Install Python dependencies:



python -m pip install -r requirements.txt

8\. Operator Deployment



Deploy operator:



python deployoperator.py



Verify:



kubectl get pods



Expected:



ibm-fncm-operator   Running

9\. Run Prerequisites Script (Gather Mode)

python prerequisites.py gather



Provide required configuration:



LDAP settings



Database settings



Object store names



Admin users



Ingress hostname



Storage class



10\. Generate Deployment Artifacts

python prerequisites.py generate



Generated artifacts include:



Database SQL templates



Kubernetes secrets



FNCMCluster Custom Resource YAML



Artifacts location:



generatedFolder/

11\. Validate \& Apply



Run validation:



python prerequisites.py validate



Validation checks:



LDAP connectivity



Database connectivity



User \& group existence



Storage class



SSL configuration



If validation passes:



Apply secrets? → Yes

Apply CR? → Yes

12\. Deployment Verification



Monitor pods:



kubectl get pods -w



Expected:



fncmdeploy-cpe-deploy        Running

fncmdeploy-navigator-deploy  Running

fncmdeploy-cmis-deploy       Running

fncmdeploy-graphql-deploy    Running

fncmdeploy-ier-deploy        Running

13\. Accessing ACCE



Recommended method for Docker Desktop:



kubectl port-forward svc/fncmdeploy-cpe-svc 9443:9443



Open:



https://localhost:9443/acce



Accept certificate warning and login with configured admin credentials.



14\. Optional Ingress Configuration



Add to Windows hosts file:



127.0.0.1 filenet.local



Access:



https://filenet.local/acce



If you receive 404:



kubectl describe ingress fncmdeploy-fncm-ingress



Verify path rules.



15\. Troubleshooting

LDAP Bind Fails



Verify Base DN



Verify Bind DN password



Confirm firewall allows port 389



Confirm user exists in AD



Database Connection Fails



Verify service name



Check Oracle listener status



Test connection manually



Pods Stuck in Init



Check logs:



kubectl logs <pod-name>

16\. Security Considerations



Do NOT commit:



Real passwords



.toml files with credentials



generatedFolder/



SSL private keys



Example .gitignore:



generatedFolder/

\*.toml

\*.log

\*.secret

\*.key

\*.crt

Deployment Status



Tested and verified working with:



Docker Desktop Kubernetes



Oracle 19c



Microsoft Active Directory



IBM FileNet 5.7.0 Containers

