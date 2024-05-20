using RollsMary.Share.Global;
using RollsMary.Share.Resources;
using StartUpRollsClient.UpdateClientService;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Security.AccessControl;
using System.Windows;
using System.Xml.Serialization;

namespace UpdateRollsClientWpf {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class MainWindow : Window {

        private UpdateRollsClient.Service.UpdateClientRepository __repository = new UpdateRollsClient.Service.UpdateClientRepository();
        private string __RollsMaryFolder = "RollsMary"; //use app.config to get
        private Process __maryProcess;
        private Process[] __foundProcesses;
        private bool __autoUpdateOn = true;
        private string __currentPath = "";
        private string __parentPath = "";
        private bool __needUpdate = false;

        private string __registryCageValue = "";
        public MainWindow() {
            InitializeComponent();
            OK.IsEnabled = false;
            __currentPath = System.Windows.Forms.Application.StartupPath;
            __parentPath = Directory.GetParent(__currentPath).FullName;// + "\\" + RollsMaryFolder;
            //UpdateProcess();
            if (GetWebConfigValue("AutoUpdateOn") == "False")
                __autoUpdateOn = false;
            string endPointAddress = GetWebConfigValue("EndPointAddress");
            __RollsMaryFolder = GetWebConfigValue("RollsMaryFolderName");
            SysInfo.UPDATETOOLS_ENDPOINT = endPointAddress;
            LoadRegister();
            try {
                if (__autoUpdateOn) {
                    if (!Directory.Exists(__parentPath + "\\tmpFolder") && !Directory.Exists(__parentPath + "\\Checked")) {
                        CheckUpdateMary();
                    }
                    else {
                        UpdateProcess();
                    }
                }
                else {
                    //if (currentPath != parentPath)
                    StartAndClose();
                }
            }
            catch (Exception e) {
                UpdateLogText.Text += Lang.global_txtUpdateRollsClient + Lang.msgErrFail + "\r\n" + e.Message + "\r\n";
            }
        }

        private void StartAndClose() {
            try {
                if (Environment.GetCommandLineArgs().Length == 1)
                    StartRollsMary();
                else
                    this.Close();
            }
            catch {
                UpdateLogText.Text += Lang.txtSystem + Lang.txtProcessFailed;
            }
        }

        public string GetWebConfigValue(string pName) {
            string _rtn = string.Empty;
            if (System.Configuration.ConfigurationSettings.AppSettings[pName] != null) {
                _rtn = System.Configuration.ConfigurationSettings.AppSettings[pName].ToString();
            }
            return _rtn;
        }

        protected void LoadRegister() {
            try {
                //Read xml setting
                WPFClientSetting _setting = GetClientSetting(SysInfo.STR_ENDPOINT);
                __registryCageValue = _setting.CageCodeIn;

            }
            catch (Exception) {
                __registryCageValue = "";
            }
        }

        private WPFClientSetting GetClientSetting(string pEndPointAddress) {

            string __settingFilePath = __parentPath + "\\setting.xml";
            WPFClientSetting _rtn = new WPFClientSetting();
            XmlSerializer serializer = new XmlSerializer(typeof(SettingLst));
            if (!System.IO.File.Exists(__settingFilePath)) {
                return _rtn;
            }

            string _settingXML = System.IO.File.ReadAllText(__settingFilePath);
            using (StringReader reader = new StringReader(_settingXML)) {
                SettingLst _settingLst = (SettingLst)(serializer.Deserialize(reader));

                _rtn.CageCodeIn = _settingLst.Items.Select(s => s.CageCodeIn).FirstOrDefault();
                _rtn.TelExtNo = _settingLst.Items.Select(s => s.TelExtNo).FirstOrDefault();
                var _qEndPoint = _settingLst.Items.Where(q => q.WCFEndPoint == pEndPointAddress);
                if (_qEndPoint.Any()) {
                    _rtn = _qEndPoint.FirstOrDefault();
                }
                else {
                    _rtn.WCFEndPoint = pEndPointAddress;
                    _rtn.IsCounter = "N";
                }
            }

            return _rtn;
        }


        public void UpdateProcess() {
            DirectoryInfo directoryInfo = Directory.GetParent(Directory.GetCurrentDirectory());
            //string parentPath = directoryInfo.FullName;
            //string parentPath = Directory.GetCurrentDirectory();
            try {
                Process[] foundProcesses = Process.GetProcessesByName("RollsMary.Core");
                foreach (Process p in foundProcesses) {
                    p.Kill();
                    p.WaitForExit();
                }
                string newLine = "\r\n";
                int updateCount = 0;
                string tmpFolderPath = __parentPath + "\\tmpFolder";
                int totalFilesCount = Directory.GetFiles(tmpFolderPath, "*", SearchOption.AllDirectories).Length;
                FileSecurity fileSecure = new FileSecurity();
                //WriteEventLog(parentPath);
                UpdateLogText.Text += Lang.txtProcessUpdate + newLine;

                if (Directory.Exists(tmpFolderPath)) {
                    string[] fileList = Directory.GetFiles(tmpFolderPath);
                    string[] subFolderLst = Directory.GetDirectories(tmpFolderPath, "*", SearchOption.AllDirectories);
                    //WriteEventLog(tmpFolderPath + " " + Directory.Exists(tmpFolderPath));
                    foreach (string fileName in fileList) {
                        if (File.Exists(__parentPath + fileName.Replace(tmpFolderPath, ""))) {
                            //WriteEventLog("Delete: " + parentPath + fileName.Replace(tmpFolderPath, ""));
                            File.SetAttributes(__parentPath + fileName.Replace(tmpFolderPath, ""), FileAttributes.Normal);
                            File.Delete(__parentPath + fileName.Replace(tmpFolderPath, ""));
                        }
                        //WriteEventLog(fileName + " to " + parentPath + fileName.Replace(tmpFolderPath, ""));
                        File.Move(fileName, __parentPath + fileName.Replace(tmpFolderPath, ""));
                        updateCount++;
                        UpdateLogText.Text += Lang.txtUpdated + " " + System.IO.Path.GetFileName(fileName) + newLine;
                        UpdateLogText.Focus();
                        UpdateLogText.CaretIndex = UpdateLogText.Text.Length;
                        UpdateLogText.ScrollToEnd();
                        Counter.Text = "Updated " + updateCount + "/" + totalFilesCount + " files.";
                        //File.Copy(fileName, parentPath + fileName.Replace(tmpFolderPath, ""), true);
                    }
                    foreach (string subFolder in subFolderLst) {
                        fileList = Directory.GetFiles(subFolder);
                        foreach (string fileName in fileList) {
                            if (File.Exists(__parentPath + fileName.Replace(tmpFolderPath, ""))) {
                                //WriteEventLog("Delete: " + parentPath + fileName.Replace(tmpFolderPath, ""));
                                File.SetAttributes(__parentPath + fileName.Replace(tmpFolderPath, ""), FileAttributes.Normal);
                                File.Delete(__parentPath + fileName.Replace(tmpFolderPath, ""));
                            }
                            int index = fileName.Replace(tmpFolderPath, "").LastIndexOf("\\");
                            if (index > 0) {
                                if (!Directory.Exists(__parentPath + "\\" + fileName.Replace(tmpFolderPath, "").Substring(0, index))) {
                                    //WriteEventLog("Create " + parentPath + "\\" + fileName.Replace(tmpFolderPath, "").Substring(0, index));
                                    Directory.CreateDirectory(__parentPath + "\\" + fileName.Replace(tmpFolderPath, "").Substring(0, index));
                                }
                            }
                            File.Move(fileName, __parentPath + fileName.Replace(tmpFolderPath, ""));
                            updateCount++;
                            UpdateLogText.Text += Lang.txtUpdated + " " + System.IO.Path.GetFileName(fileName) + newLine;
                            UpdateLogText.Focus();
                            UpdateLogText.CaretIndex = UpdateLogText.Text.Length;
                            UpdateLogText.ScrollToEnd();
                            Counter.Text = "Updated " + updateCount + "/" + totalFilesCount + " files.";
                            //Console.WriteLine("Upload")
                            //File.Copy(fileName, parentPath + fileName.Replace(tmpFolderPath, ""), true);

                            //WriteEventLog("Copy " + fileName + " to " + parentPath + fileName.Replace(tmpFolderPath, ""));
                        }
                    }
                    Directory.Delete(tmpFolderPath, true);
                    //Directory.Delete(tmpFolderPath);
                }
                UpdateLogText.Text += Lang.txtUpdated + " " + updateCount + "/" + totalFilesCount + " files." + newLine;
                UpdateLogText.Focus();
                UpdateLogText.CaretIndex = UpdateLogText.Text.Length;
                UpdateLogText.ScrollToEnd();
                OK.IsEnabled = true;
                //Console.WriteLine("Press enter to restart...");
                //Console.ReadLine();
                //maryProcess.Start();
            }
            catch (Exception e) {
                WriteEventLog("Exception: " + e.Message);
                UpdateLogText.Text += Lang.global_txtUpdateRollsClient + Lang.msgErrFail + "\r\n";
            }
        }
        public static void WriteEventLog(string logText) {
            if (!EventLog.SourceExists("UpdateRollsClient"))
                EventLog.CreateEventSource("UpdateRollsClient", "Application");

            EventLog.WriteEntry("UpdateRollsClient", logText);
        }

        private void OK_Click(object sender, RoutedEventArgs e) {
            OK.IsEnabled = false;
            StartRollsMary();
        }

        private void StartRollsMary() {
            __maryProcess = new Process();
            __maryProcess.StartInfo.FileName = __parentPath + "\\RollsMary.Core.exe";
            __maryProcess.StartInfo.Arguments = "UpdateClient";
            __maryProcess.Start();
            //this.Close();
        }

        //public void CheckUpdateClient() {
        //    string updateFolder = "UpdateRollsClient\\";
        //    CheckUpdate(updateFolder, false);
        //}

        public void CheckUpdateMary() {
            CheckUpdate(__RollsMaryFolder, true);
        }

        public async void CheckUpdate(string updateFolder, bool isUpdateMary = false) {
            //2024-05-15 Osborn fix
            NLog.LogManager.Configuration = new NLog.Config.XmlLoggingConfiguration(SysInfo.ApplicationPath + "NLog.config", true);
            NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();
            try {
                //UpdateLogText.Text += "start";
                Dictionary<string, DateTime> fileDateTimeDict = new Dictionary<string, DateTime>();
                string checkingFolderPath = __parentPath + "\\";// + "\\" + updateFolder + "\\";
                                                                //MessageBox.Show("UT" + checkingFolderPath);
                CheckUpdateAppFileRp rp = new CheckUpdateAppFileRp();
                if (!Directory.Exists(checkingFolderPath))
                    Directory.CreateDirectory(checkingFolderPath);
                if (Directory.Exists(checkingFolderPath)) {
                    string[] fileNameList = Directory.GetFiles(checkingFolderPath);
                    string[] subFolderLst = Directory.GetDirectories(checkingFolderPath, "*", SearchOption.AllDirectories);

                    for (int i = 0; i < fileNameList.Length; i++) {
                        DateTime fileLWDateTime = File.GetLastWriteTimeUtc(fileNameList[i]);
                        if (!fileDateTimeDict.ContainsKey(fileNameList[i].Replace(checkingFolderPath, "")))
                            fileDateTimeDict.Add(fileNameList[i].Replace(checkingFolderPath, ""), fileLWDateTime);
                    }

                    for (int i = 0; i < subFolderLst.Length; i++) {
                        fileNameList = Directory.GetFiles(subFolderLst[i]);
                        for (int f = 0; f < fileNameList.Length; f++) {
                            DateTime fileLWDateTime = File.GetLastWriteTimeUtc(fileNameList[f]);
                            if (!fileDateTimeDict.ContainsKey(fileNameList[f].Replace(checkingFolderPath, "")))
                                fileDateTimeDict.Add(fileNameList[f].Replace(checkingFolderPath, ""), fileLWDateTime);
                        }
                    }
                    //IsBusy = true;
                    //UpdateLogText.Text += __registryCageValue;
                    string _endPoint = __repository.GetEndPointByCageCodeIn(__registryCageValue);
                    //UpdateLogText.Text += _endPoint;
                    _Log.Fatal("Send request check update " + updateFolder + " Path : " + _endPoint + " Cage Value : " + __registryCageValue + " " + DateTime.Now);
                    UpdateLogText.Text += Lang.txtCheckingUpdate + " \r\n";
                    rp = await __repository.CheckUpdateAppFileAsync(new CheckUpdateAppFileRt() { wFileInfoDict = fileDateTimeDict, wFolderName = updateFolder }, _endPoint);
                    _Log.Fatal("Response check update " + updateFolder + " Rtn : " + rp.msg + " " + DateTime.Now);
                    //UpdateLogText.Text += rp.msg + "\r\n";

                    if (rp != null && rp.wLst != null && rp.wLst.Count > 0) {
                        //if (isUpdateMary) {
                        if (Directory.Exists(checkingFolderPath + "\\tmpFolder"))
                            Directory.Delete(checkingFolderPath + "\\tmpFolder");
                        Directory.CreateDirectory(checkingFolderPath + "\\tmpFolder");
                        checkingFolderPath = checkingFolderPath + "\\tmpFolder";
                        //}

                        foreach (string fileName in rp.wLst.Keys) {
                            int index = fileName.LastIndexOf("\\");
                            if (index > 0) {
                                if (!Directory.Exists(checkingFolderPath + "\\" + fileName.Substring(0, index)))
                                    Directory.CreateDirectory(checkingFolderPath + "\\" + fileName.Substring(0, index));
                            }
                            _Log.Fatal("Download " + checkingFolderPath + "\\" + fileName);
                            File.WriteAllBytes(checkingFolderPath + "\\" + fileName, rp.wLst[fileName]);
                            FileInfo fileInfo = new FileInfo(checkingFolderPath + "\\" + fileName);
                            //a.Delete();
                            fileInfo = rp.wFileInfoDict[fileName];
                            File.SetCreationTimeUtc(checkingFolderPath + "\\" + fileName, rp.wFileDateTimeDict[fileName].CreationTimeUtc);
                            File.SetLastAccessTimeUtc(checkingFolderPath + "\\" + fileName, rp.wFileDateTimeDict[fileName].LastAccessTimeUtc);
                            File.SetLastWriteTimeUtc(checkingFolderPath + "\\" + fileName, rp.wFileDateTimeDict[fileName].LastWriteTimeUtc);
                            if (!Directory.Exists(checkingFolderPath + "\\" + fileName))
                                _Log.Fatal("Download fail " + checkingFolderPath + "\\" + fileName);
                        }
                        if (isUpdateMary) {
                            UpdateProcess();
                        }
                        //IsBusy = false;
                    }
                    else {
                        //if (currentPath != parentPath/* + "\\" + updateFolder*/)
                        StartAndClose();
                    }
                    //IsBusy = false;
                }
            }
            catch (Exception e) {
                UpdateLogText.Text += Lang.global_msgConnectTimeOut + " " + Lang.global_txtUpdateRollsClient + Lang.msgErrFail + "\r\n";
                //2024-05-15 Osborn add, trace update fail
                _Log.Fatal("Check update fail \r\n" + e.Message + "\r\n detail:" + e.InnerException);
            }
        }
    }
}
