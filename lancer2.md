 tree /F /A > sf.txt 

Postgresql

Arret postgres
& "D:\don't touch\PostgreSQL\18\bin\pg_ctl.exe" -D "D:\don't touch\PostgreSQL\18\data" stop

redenarre postgres
& "D:\don't touch\PostgreSQL\18\bin\pg_ctl.exe" -D "D:\don't touch\PostgreSQL\18\data" -l "D:\don't touch\PostgreSQL\18\data\demarrage.log" start

veifier 
& "D:\don't touch\PostgreSQL\18\bin\pg_ctl.exe" -D "D:\don't touch\PostgreSQL\18\data" status

-----------------------------
ant
$env:JAVA_HOME = "D:\don't touch\jdk1.8.0_441"
$env:ANT_HOME = "D:\don't touch\apache-ant-1.10.14-bin\apache-ant-1.10.14"
$env:Path = "$env:JAVA_HOME\bin;$env:ANT_HOME\bin;$env:Path"

java -version
javac -version
ant -version
ant -diagnostics | Select-String "java.home|java.version"

Remove-Item ".\build-file\ear\socobis-ejb.jar" -Force

ant clean
ant

-----------------------------------------------------


wildFly
$env:JAVA_HOME = "D:\don't touch\jdk1.8.0_441"
cd "D:\don't touch\wildfly-10.1.0.Final\bin"
.\standalone.bat


arreter wildfly
jboss-cli.bat --connect command=:shutdown
Stop-Process -Id (Get-NetTCPConnection -LocalPort 8080 -State Listen | Select-Object -First 1).OwningProcess


socobis-ejb/src/java/apj.properties et 
aigle-_-d_or/socobis-ejb/src/java/apj.properties. 
apj.connection.user=postgres

D:\Documents\GitHub\Aigledorfinale\build-aigledor.xml



build.xml et D:\Documents\GitHub\Aigledorfinale\build-aigledor.xml

D:\don't touch\wildfly-10.1.0.Final\standalone\deployments


