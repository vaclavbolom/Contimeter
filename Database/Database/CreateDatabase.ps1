param(
[string]$InputFolder = "C:\Users\czvabol\source\repos\MachineLearningCore\database\IOT\Database",
[string]$DBhost = "20.215.232.231",
[string]$DBPort = "5432",
[string]$DBName = "sensordata",
[string]$DBUser = "postgres",
[string]$Group = 'contimeter'
)

$ScriptTotalFN = -join($InputFolder,"ScriptTotal.sql")
Add-Content $ScriptTotalFN ""
write-Host $ScriptTotalFN

$files = Get-ChildItem $InputFolder -Filter 0*.sql -File| Sort-Object
#$Script = ""
#$ScriptTotal = ""


for ($i=0; $i -lt $files.Count; $i++) {
    #$Script = Get-Content -Path $files[$i].FullName
	#write-Host $Script
	#$ScriptTotal = -join($ScriptTotal , $Script )
    write-Host $files[$i].FullName #$DBhost $DBPort $DBName $DBUser
	$Script = Get-Content $files[$i].FullName
	Add-Content $ScriptTotalFN $Script
}


#Get-Content -Path $ScriptTotalFN 
$psqlExe = 'psql.exe'
& $psqlExe "-h$DBhost" "-p $DBPort" "-U$DBUser" "-d$DBName" "-f$ScriptTotalFN"

$cmdOutput = psql.exe "-h$DBhost" "-p $DBPort" "-U$DBUser" "-d$DBName" -qAt -c"select tablename from pg_tables where schemaname = 'ml'"
$cmdOutput

psql.exe "-h$DBhost" "-p $DBPort" "-U$DBUser" "-d$DBName" -qAt -c"create group $Group with user $DBUser"

psql.exe "-h$DBhost" "-p $DBPort" "-U$DBUser" "-d$DBName" -qAt -c"alter schema ml owner to $Group"

foreach ($table in $cmdOutput)
{
	$AlterScript = "alter table ml.$table owner to $Group"
	$AlterScript
	psql.exe "-h$DBhost" "-p $DBPort" "-U$DBUser" "-d$DBName" -qAt -c"$AlterScript"
	"current table: " + $table
}


# Remove-Item $ScriptTotalFN

