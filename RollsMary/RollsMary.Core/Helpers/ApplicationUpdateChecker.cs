using RollsMary.Core.CoreService;
using RollsMary.Share.Global;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Threading;
using System.Windows;
using System.Windows.Threading;

namespace RollsMary.Core {

    public static class ApplicationUpdateChecker {
        public static Service.ICoreRepository CoreRepository;

        public static void CheckUpdate(string pUpdateFolder, bool pIsUpdateMary = false, string pLocationGrp = "mac01") {
            if (CoreRepository == null)
                return;

            Dictionary<string, DateTime> _fileDateTimeDict = new Dictionary<string, DateTime>();
            string _startupPath = System.Windows.Forms.Application.StartupPath;
            string _updateFolderPath = _startupPath + "\\" + (string.IsNullOrEmpty(pUpdateFolder) ? "" : (pUpdateFolder + "\\"));

            if (!Directory.Exists(_startupPath + "\\" + pUpdateFolder))
                Directory.CreateDirectory(_startupPath + "\\" + pUpdateFolder);
            if (Directory.Exists(_startupPath + "\\" + pUpdateFolder)) {
                string[] _fileNameList = Directory.GetFiles(_updateFolderPath);
                string[] _subFolderLst = Directory.GetDirectories(_updateFolderPath, "*", SearchOption.AllDirectories);

                for (int i = 0; i < _fileNameList.Length; i++) {
                    DateTime _fileLWDateTime = File.GetLastWriteTimeUtc(_fileNameList[i]);
                    if (!_fileDateTimeDict.ContainsKey(_fileNameList[i].Replace(_updateFolderPath, "")))
                        _fileDateTimeDict.Add(_fileNameList[i].Replace(_updateFolderPath, ""), _fileLWDateTime);
                }

                for (int i = 0; i < _subFolderLst.Length; i++) {
                    _fileNameList = Directory.GetFiles(_subFolderLst[i]);
                    for (int f = 0; f < _fileNameList.Length; f++) {
                        DateTime fileLWDateTime = File.GetLastWriteTimeUtc(_fileNameList[f]);
                        if (!_fileDateTimeDict.ContainsKey(_fileNameList[f].Replace(_updateFolderPath, "")))
                            _fileDateTimeDict.Add(_fileNameList[f].Replace(_updateFolderPath, ""), fileLWDateTime);
                    }
                }

                CheckUpdateAppFileRp _rp = new CheckUpdateAppFileRp();
                NLog.LogManager.Configuration = new NLog.Config.XmlLoggingConfiguration(SysInfo.ApplicationPath + "NLog.config", true);
                NLog.Logger _log = NLog.LogManager.GetCurrentClassLogger();

                string _updateEndPoint = "";
                GetUpdateEndPointRp _endPointRp = new GetUpdateEndPointRp();
                _endPointRp = CoreRepository.GetUpdateEndPoint(new GetUpdateEndPointRt() { pLocationGrp = pLocationGrp });
                if (_endPointRp != null) {
                    _updateEndPoint = _endPointRp.wUpdateEndPoint;
                }
                if (string.IsNullOrEmpty(_updateEndPoint)) {
                    if (SysInfo.mSysTable.Where(s => s.wLocationGrp == "" && s.wItemCode == "UPDATE_ENDPOINT").Count() > 0)
                        _updateEndPoint = SysInfo.mSysTable.Where(s => s.wLocationGrp == "" && s.wItemCode == "UPDATE_ENDPOINT").FirstOrDefault().wValue;
                    if (SysInfo.mSysTable.Where(s => s.wLocationGrp == pLocationGrp && s.wItemCode == "UPDATE_ENDPOINT").Count() > 0)
                        _updateEndPoint = SysInfo.mSysTable.Where(s => s.wLocationGrp == pLocationGrp && s.wItemCode == "UPDATE_ENDPOINT").FirstOrDefault().wValue;
                }
                if (pIsUpdateMary)
                    _rp = CoreRepository.CheckUpdateAppFile(new CheckUpdateAppFileRt() { wFileInfoDict = _fileDateTimeDict, wFolderName = "RollsMary" }, _updateEndPoint);
                else
                    _rp = CoreRepository.CheckUpdateAppFile(new CheckUpdateAppFileRt() { wFileInfoDict = _fileDateTimeDict, wFolderName = pUpdateFolder }, _updateEndPoint);

                if (_rp != null && _rp.wLst != null && _rp.wLst.Count > 0) {
                    if (pIsUpdateMary) {
                        if (Directory.Exists(_updateFolderPath + "\\tmpFolder"))
                            Directory.Delete(_updateFolderPath + "\\tmpFolder");
                        Directory.CreateDirectory(_updateFolderPath + "\\tmpFolder");
                        _updateFolderPath = _updateFolderPath + "\\tmpFolder";
                    }

                    foreach (string _fileName in _rp.wLst.Keys) {
                        int index = _fileName.LastIndexOf("\\");
                        if (index > 0) {
                            if (!Directory.Exists(_updateFolderPath + "\\" + _fileName.Substring(0, index)))
                                Directory.CreateDirectory(_updateFolderPath + "\\" + _fileName.Substring(0, index));
                        }
                        _log.Fatal("Download " + _updateFolderPath + "\\" + _fileName);
                        File.WriteAllBytes(_updateFolderPath + "\\" + _fileName, _rp.wLst[_fileName]);
                        FileInfo fileInfo = new FileInfo(_updateFolderPath + "\\" + _fileName);

                        fileInfo = _rp.wFileInfoDict[_fileName];
                        File.SetCreationTimeUtc(_updateFolderPath + "\\" + _fileName, _rp.wFileDateTimeDict[_fileName].CreationTimeUtc);
                        File.SetLastAccessTimeUtc(_updateFolderPath + "\\" + _fileName, _rp.wFileDateTimeDict[_fileName].LastAccessTimeUtc);
                        File.SetLastWriteTimeUtc(_updateFolderPath + "\\" + _fileName, _rp.wFileDateTimeDict[_fileName].LastWriteTimeUtc);
                        if (!File.Exists(_updateFolderPath + "\\" + _fileName))
                            _log.Fatal("Download fail " + _updateFolderPath + "\\" + _fileName);
                    }

                    if (pIsUpdateMary) {
                        string currentPath = Directory.GetCurrentDirectory();
                        string updateToolsPath = System.Windows.Forms.Application.StartupPath + "\\StartUpRollsClient";
                        Process _myProcess = new Process();
                        _myProcess.StartInfo.FileName = updateToolsPath + "\\StartUpRollsClient.exe";
                        _myProcess.StartInfo.Arguments = "RollsMary";
                        _myProcess.Start();

                        Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (ThreadStart)delegate () {
                            Application.Current.Shutdown();
                        });
                    }
                }
            }
        }
    }
}