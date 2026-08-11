# RollsMary.Drill.Cli

演练 CLI：登录 / 列表 / **按 page-api-map 批量页面契约测试**。

## 编译（Windows）

```bat
set CSC=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe
set BIN=C:\inetpub\wwwroot\RollsMary.Wcf\bin
%CSC% /nologo /t:exe /out:C:\src\RollsMary.Drill.Cli.exe ^
  /r:System.dll /r:System.Core.dll /r:System.Runtime.Serialization.dll /r:System.ServiceModel.dll ^
  /r:%BIN%\RollsMary.Wcf.dll /r:%BIN%\RollsMary.Data.dll /r:%BIN%\RollsMary.Share.dll /r:%BIN%\Acs.Gz.ServiceModel.dll ^
  Program.cs
copy /Y %BIN%\*.dll C:\src\
copy /Y <repo>\docs\系统演练\清单\page-api-map.json C:\src\page-api-map.json
```

## 命令

```bat
RollsMary.Drill.Cli.exe login
RollsMary.Drill.Cli.exe status
RollsMary.Drill.Cli.exe inventory --map C:\src\page-api-map.json
RollsMary.Drill.Cli.exe page AGENTLST --map C:\src\page-api-map.json
RollsMary.Drill.Cli.exe pages --tier P0 --map C:\src\page-api-map.json --out C:\src\page-results
RollsMary.Drill.Cli.exe pages --modules Agent,Marker --require-data
```

## 映射表

仓库：`docs/系统演练/清单/page-api-map.json`
