using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.IO;
using RollsMary.Share.Global.Constants;

using RollsMary.Data.Infos;
using RollsMary.Data.Infos.Core;
using RollsMary.Data;
using RollsMary.Data.DataContext;
using RollsMary.Data.DataContext.CoreContext;
using System.Diagnostics;
using System.Configuration;

namespace RollsMary.Web.Helpers {
    public class FileServerHelper {
        private List<GetFileServerInfoResult> __sysTableLst = new List<GetFileServerInfoResult>();

        #region Access File Server
        public bool TestConnectFileServer(ref string _msg) {
            bool _rtn = false;
            _msg = String.Empty;
            _msg = GetFileServerInfo();

            if (__sysTableLst.Count != 4) {
                _msg = "System Setting of file server is not correct";
            }
            string _domain = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_DOMAIN").Select(s => s.wValue).FirstOrDefault();
            string _domainLogin = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_USER").Select(s => s.wValue).FirstOrDefault();
            string _domainPW = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_PW").Select(s => s.wValue).FirstOrDefault();
            string _basePath = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_BASE").Select(s => s.wValue).FirstOrDefault();
            try {
                using (ImpersonatedUser _impersonate = new ImpersonatedUser(_domainLogin, _domain, _domainPW)) {
                    _rtn = true;
                }
            }
            catch (Exception ex) {
                _msg = ex.Message;
                _rtn = false;
            }
            return _rtn;
        }

        public bool WriteFileToFileServer(string pCategory, string pRefRowID, string pType, Int64 pFileRowID, string pFileExt, Byte[] pFile) {
            bool _rtn = false;
            //List<mSysTable> _sysTableLst = ObjectContext.mSysTable.Where(q => q.wItemCode.StartsWith("FILESERVER")).ToList();
            string _msg = String.Empty;
            _msg = GetFileServerInfo();

            if (__sysTableLst.Count != 4) {
                _msg = "System Setting of file server is not correct";
            }

            string _domain = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_DOMAIN").Select(s => s.wValue).FirstOrDefault();
            string _domainLogin = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_USER").Select(s => s.wValue).FirstOrDefault();
            string _domainPW = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_PW").Select(s => s.wValue).FirstOrDefault();
            string _basePath = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_BASE").Select(s => s.wValue).FirstOrDefault();
            string _filePath = _basePath + "\\" + pCategory.ToString() + "\\" + pRefRowID + "\\" + (pType == FileType.DOC.ToString() ? FileType.DOC.ToString() : "PHOTO") + "\\";
            string _fullPath = _filePath + pType.ToString() + "-" + pFileRowID + "." + pFileExt;

            try {
                using (ImpersonatedUser _impersonate = new ImpersonatedUser(_domainLogin, _domain, _domainPW)) {
                    CreateMissingFolder(_basePath, _filePath);

                    // Move Exsisting Photo to Archive
                    if (pType != FileType.DOC.ToString()) {
                        string[] _imageExists = Directory.GetFiles(_filePath, pType.ToString() + "-*");
                        foreach (string _imageFile in _imageExists) {
                            File.Move(_filePath + Path.GetFileName(_imageFile), _filePath + "\\Archive\\" + Path.GetFileName(_imageFile));
                        }
                    }

                    File.WriteAllBytes(_fullPath, pFile);
                    _rtn = true;
                }
            }
            catch (Exception ex) {
                _rtn = false;
            }

            return _rtn;
        }

        public Byte[] ReadFileFromFileServer(string pCategory, string pRefRowID, string pType, Int64 pFileRowID, string pFileExt) {
            //List<mSysTable> _sysTableLst = ObjectContext.mSysTable.Where(q => q.wItemCode.StartsWith("FILESERVER")).ToList();
            string _msg = String.Empty;
            _msg = GetFileServerInfo();

            string _domain = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_DOMAIN").FirstOrDefault().wValue;
            string _domainLogin = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_USER").FirstOrDefault().wValue;
            string _domainPW = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_PW").FirstOrDefault().wValue;
            string _basePath = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_BASE").FirstOrDefault().wValue;
            string _filePath = _basePath + "\\" + pCategory.ToString() + "\\" + pRefRowID + "\\" + (pType == FileType.DOC.ToString() ? FileType.DOC.ToString() : "PHOTO") + "\\";
            string _fullPath = _filePath + pType.ToString() + "-" + pFileRowID + "." + pFileExt;

            try {
                using (ImpersonatedUser _impersonate = new ImpersonatedUser(_domainLogin, _domain, _domainPW)) {
                    FileStream _fs = File.OpenRead(_fullPath);
                    byte[] _bytes = new byte[_fs.Length];
                    _fs.Read(_bytes, 0, Convert.ToInt32(_fs.Length));

                    if (_fs != null) {
                        _fs.Close();
                        _fs.Dispose();
                    }

                    return _bytes;
                }
            }
            catch (Exception ex) {
                return new byte[0];
            }
        }

        public bool ArchiveFileFromFileServer(string pCategory, string pRefRowID, string pType, Int64 pFileRowID, string pFileExt) {
            bool _rtn = false;
            //List<mSysTable> _sysTableLst = ObjectContext.mSysTable.Where(q => q.wItemCode.StartsWith("FILESERVER")).ToList();
            string _msg = String.Empty;
            _msg = GetFileServerInfo();

            string _domain = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_DOMAIN").Select(s => s.wValue).FirstOrDefault();
            string _domainLogin = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_USER").Select(s => s.wValue).FirstOrDefault();
            string _domainPW = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_PW").Select(s => s.wValue).FirstOrDefault();
            string _basePath = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_BASE").Select(s => s.wValue).FirstOrDefault();
            string _filePath = _basePath + "\\" + pCategory.ToString() + "\\" + pRefRowID + "\\" + (pType == FileType.DOC.ToString() ? FileType.DOC.ToString() : "PHOTO") + "\\";
            string _file = pType.ToString() + "-" + pFileRowID + "." + pFileExt;
            string _fullPath = _filePath + _file;
            try {
                using (ImpersonatedUser _impersonate = new ImpersonatedUser(_domainLogin, _domain, _domainPW)) {
                    File.Move(_filePath + _file, _filePath + "\\Archive\\" + _file);
                    _rtn = true;
                }
            }
            catch { }

            return _rtn;
        }

        public void CreateMissingFolder(string pBasePath, string pPathOnly) {
            List<string> _directory = pPathOnly.Replace(pBasePath, "").Split("\\".ToCharArray(), StringSplitOptions.RemoveEmptyEntries).ToList();
            _directory.Add("Archive");
            string _checkingDir = pBasePath;

            foreach (string _dir in _directory) {
                _checkingDir = _checkingDir + "\\" + _dir;
                if (!System.IO.Directory.Exists(_checkingDir)) {
                    System.IO.Directory.CreateDirectory(_checkingDir);
                }
            }
        }

        public Dictionary<string, byte[]> CheckUpdateFileFromFileServer(Dictionary<string, DateTime> clientFileDict, string folderName,
                                                                ref Dictionary<string, DateTime> fileDateTimeDict, ref Dictionary<string, FileInfo> fileInfoDict) {
            //List<mSysTable> _sysTableLst = ObjectContext.mSysTable.Where(q => q.wItemCode.StartsWith("FILESERVER")).ToList();
            string _msg = String.Empty;
            _msg = GetFileServerInfo();
            Dictionary<string, byte[]> serverFileDict = new Dictionary<string, byte[]>();
            fileDateTimeDict = new Dictionary<string, DateTime>();
            //string _domain = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_DOMAIN").FirstOrDefault().wValue;
            //string _domainLogin = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_USER").FirstOrDefault().wValue;
            //string _domainPW = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_PW").FirstOrDefault().wValue;
            //string _basePath = __sysTableLst.Where(q => q.wItemCode == "FILESERVER_BASE").FirstOrDefault().wValue;
            //string _domain = GetWebConfigValue("DomainName");
            //string _domainLogin = GetWebConfigValue("UserName");
            //string _domainPW = GetWebConfigValue("Password");
            string _excludeFile = GetWebConfigValue("ExcludeFile");
            //string[] _excludeFileLst = _excludeFile.Replace("*", "").Split(',');
            List<string> _excludeFileLst = _excludeFile.Replace("*", "").Split(',').ToList();
            _excludeFileLst.Add(".log");
            _excludeFileLst.Add(".config");

            //string _basePath = GetWebConfigValue("UpdatePath");
            string _basePath = System.Web.Hosting.HostingEnvironment.ApplicationPhysicalPath;

            string _filePath = _basePath + "\\" + folderName + "\\";

            string _currentPath = Directory.GetCurrentDirectory();

            //try {
            //    using (ImpersonatedUser _impersonate = new ImpersonatedUser(_domainLogin, _domain, _domainPW)) {
            string[] fileNameList = Directory.GetFiles(_filePath);
            List<string> updateFileList = new List<string>();
            string[] subFolderLst = Directory.GetDirectories(_filePath, "*", SearchOption.AllDirectories);
            //loop parent folder
            for (int i = 0; i < fileNameList.Length; i++) {
                if (!_excludeFileLst.Contains(Path.GetExtension(fileNameList[i]))) {
                    string serverFileName = Path.GetFileName(fileNameList[i]);
                    if (!clientFileDict.ContainsKey(serverFileName)) {
                        updateFileList.Add(serverFileName);
                    }
                    else {
                        DateTime serverFiledateTime = File.GetLastWriteTimeUtc(fileNameList[i]);
                        if (clientFileDict[serverFileName] < serverFiledateTime)
                            updateFileList.Add(serverFileName);
                    }
                }
            }
            //loop subfolder
            for (int f = 0; f < subFolderLst.Length; f++) {
                fileNameList = Directory.GetFiles(subFolderLst[f]);
                for (int i = 0; i < fileNameList.Length; i++) {
                    if (!_excludeFileLst.Contains(Path.GetExtension(fileNameList[i]))) {
                        string serverFileName = fileNameList[i].Replace(_filePath, "");
                        if (!clientFileDict.ContainsKey(serverFileName)) {
                            updateFileList.Add(serverFileName);
                        }
                        else {
                            DateTime serverFiledateTime = File.GetLastWriteTimeUtc(fileNameList[i]);
                            if (clientFileDict[serverFileName] < serverFiledateTime)
                                updateFileList.Add(serverFileName);
                        }
                    }
                }
            }

            for (int i = 0; i < updateFileList.Count; i++) {
                FileStream _fs = File.OpenRead(_filePath + updateFileList[i]);
                byte[] _bytes = new byte[_fs.Length];
                _fs.Read(_bytes, 0, Convert.ToInt32(_fs.Length));

                if (_fs != null) {
                    _fs.Close();
                    _fs.Dispose();
                }
                if (!serverFileDict.ContainsKey(updateFileList[i])) {
                    serverFileDict.Add(updateFileList[i], _bytes);
                    DateTime serverFiledateTime = File.GetLastWriteTimeUtc(_filePath + updateFileList[i]);
                    FileInfo fileInfo = new FileInfo(_filePath + updateFileList[i]);
                    fileDateTimeDict.Add(updateFileList[i], serverFiledateTime);
                    fileInfoDict.Add(updateFileList[i], fileInfo);
                }
            }
            //serverFileDict.Add(_currentPath, new byte[0]);
            return serverFileDict;
            //}
            //}
            //catch (Exception ex) {
            //    return serverFileDict;
            //}
        }

        public static string GetWebConfigValue(string pName) {
            string _rtn = string.Empty;
            if (System.Configuration.ConfigurationManager.AppSettings[pName] != null) {
                _rtn = System.Configuration.ConfigurationManager.AppSettings[pName].ToString();
            }
            return _rtn;
        }

        public string GetFileServerInfo() {
            CoreInfo _info = new CoreInfo();
            string _msg = String.Empty;
            __sysTableLst = _info.GetFileServerInfo(ref _msg);
            _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
            if (__sysTableLst.Count != 4) {
                _msg = "System Setting of file server is not correct";
            }
            return _msg;
        }

        #endregion
    }
}