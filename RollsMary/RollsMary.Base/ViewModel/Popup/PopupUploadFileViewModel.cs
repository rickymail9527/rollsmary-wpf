using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupUploadFileViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupUploadFileViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPUPLOADFILE;
            ModuleTitle = Lang.txtUploadFile;
            base.Set_ViewModel();
        }
        public override void Preload() {
            UcAgentVM.wAgentCodeIn = (((UploadFileModel)ParamIn).wRefRID);
            wFilePath = (((UploadFileModel)ParamIn).wFile);
            wDesc = (((UploadFileModel)ParamIn).wDesc);
            wCategory = (((UploadFileModel)ParamIn).wCategory);
            RowID = (((UploadFileModel)ParamIn).RowID);
            wIsExpiry = (((UploadFileModel)ParamIn).wStatus);
            wType = (((UploadFileModel)ParamIn).wType);
            wFileName = (((UploadFileModel)ParamIn).wFileName);
            wFileExtension = (((UploadFileModel)ParamIn).wFileExt);
            wBPlayRefNo = (((UploadFileModel)ParamIn).wRefNo);

            wRefTable = (((UploadFileModel)ParamIn).wRefTable);
            wByteFile = (((UploadFileModel)ParamIn).wByteFile);
            Set_CommandEnable(CommandLst.DelCommand, false, true);
            DocumentTypeLst = Share.Global.OptionLst.DocumentTypeLst.Options.Where(q => ((UploadFileModel)ParamIn).pShowType.ToString().Replace(" ", "").Split(',').Contains(q.Key)).ToList();
            if (wCategory == FileCategory.AgentMD.ToString()) {
                DocumentTypeLst = Share.Global.OptionLst.DocumentTypeLst.MDAgentOption.ToList();
            }

            if (string.IsNullOrEmpty(wType)) {
                wType = DocumentTypeLst.FirstOrDefault().Key;
            }
            IsEdit = PageActionType == ActionType.EDIT;//disable checkbox when insert
            base.Preload();
        }
        private ICommand _uploadFileCommand;
        private byte[] _wByteFile;
        private FileStream _fs;
        private string _wFileName;
        private string _wFileExtension;
        private string _wFilePath;
        private string _wDesc;
        private string _wCategory;
        private long _RowID = 0;
        private char _wIsExpiry;
        private bool _isNewFile = false;
        private string __wType;
        private bool _IsEdit = false;

        public ICommand UploadFileCommand {
            get {
                if (_uploadFileCommand == null) {
                    _uploadFileCommand = new RelayCommand(OnUploadFileCommand);
                }
                return _uploadFileCommand;
            }
        }

        private void OnUploadFileCommand() {
            OpenFileDialog _fileDialog = new OpenFileDialog();
            //_fileDialog.Filter = "Image files (*.jpg)|*.jpg";
            var ret = _fileDialog.ShowDialog();
            if (ret != null && ret.Value) {

                _fs = File.OpenRead(_fileDialog.FileName);
                byte[] _bytes = File.ReadAllBytes(_fileDialog.FileName);//new byte[_fs.Length];
                wByteFile = _bytes;
                wFileName = Path.GetFileNameWithoutExtension(_fileDialog.FileName);
                wFileExtension = Path.GetExtension(_fileDialog.FileName);
                wFileExtension = wFileExtension.Trim('.');
                wFilePath = Path.GetFullPath(_fileDialog.FileName);
                isNewFile = true;
                //SaveFile();
            }
        }

        public override void Run_SaveCommand() {
            //if (wType.Equals("OTHER"))
            //    SaveFile();
            //else
            Check_ActionCodeProcess("INSERT", new ModelBase() { bActionType = ActionType.INSERT }, ViewModelCode.UCPHOTOENLARGE);
            base.Run_SaveCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            try {
                switch (pFunctionCd) {
                    case ViewModelCode.UCPHOTOENLARGE:
                        if (pActionType == "INSERT") {
                            SaveFile();
                        }
                        break;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }


        public override void Run_DelCommand() {
            PageActionType = ActionType.DELETE;
            SaveFile();
            base.Run_DelCommand();
        }

        public byte[] wByteFile {
            get { return _wByteFile; }
            set {
                Set(() => wByteFile, ref _wByteFile, value);
            }
        }

        public string wFileName {
            get { return _wFileName; }
            set {
                Set(() => wFileName, ref _wFileName, value);
            }
        }
        public string wFileExtension {
            get { return _wFileExtension; }
            set {
                Set(() => wFileExtension, ref _wFileExtension, value);
            }
        }

        public string wFilePath {
            get { return _wFilePath; }
            set {
                Set(() => wFilePath, ref _wFilePath, value);
            }
        }

        public string wDesc {
            get { return _wDesc; }
            set {
                Set(() => wDesc, ref _wDesc, value);
            }
        }

        public string wCategory {
            get { return _wCategory; }
            set {
                Set(() => wCategory, ref _wCategory, value);
            }
        }

        public long RowID {
            get { return _RowID; }
            set {
                Set(() => RowID, ref _RowID, value);
            }
        }

        public Char wIsExpiry {
            get { return _wIsExpiry; }
            set {
                Set(() => wIsExpiry, ref _wIsExpiry, value);
            }
        }

        public bool isNewFile {
            get { return _isNewFile; }
            set {
                Set(() => isNewFile, ref _isNewFile, value);
            }
        }

        public string wType {
            get { return __wType; }
            set {
                Set(() => wType, ref __wType, value);
            }
        }

        public bool IsEdit {
            get { return _IsEdit; }
            set {
                Set(() => IsEdit, ref _IsEdit, value);
            }
        }

        private string __wBPlayRefNo;
        public string wBPlayRefNo {
            get { return __wBPlayRefNo; }
            set { Set(() => wBPlayRefNo, ref __wBPlayRefNo, value); }
        }

        public string wRefTable { get; set; }

        public PopupUploadFileViewModel() {
        }

        private UcAgentViewModel _ucAgentVM;

        public UcAgentViewModel UcAgentVM {
            get {
                if (_ucAgentVM == null) {
                    _ucAgentVM = new UcAgentViewModel(this.FunctionCd) { wIsEnabled = false };
                    _ucAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return _ucAgentVM;
            }
        }

        private List<Share.Models.Option> __DocumentTypeLst;
        public List<Share.Models.Option> DocumentTypeLst { get { return __DocumentTypeLst; } set { Set(() => DocumentTypeLst, ref __DocumentTypeLst, value); } }

        void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                //ContactResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                //ContactResult.wContactPersonRID = -1;
                //Load_ContactPerson(ContactResult.wAgentCodeIn);
            }
        }

        private void LoadData() {

        }

        private async void SaveFile() {
            try {
                if (wType.Contains("MD_")) {
                    wCategory = FileCategory.AgentMD.ToString();
                }

                List<GetDocumentResult> agentDocLst = new List<GetDocumentResult>();
                agentDocLst.Add(new GetDocumentResult() {
                    RowID = RowID,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCompNo = LoginInfo.wCompNo,
                    wRefTable = wRefTable,
                    wRefRID = Convert.ToInt64(((UploadFileModel)ParamIn).wRefRID),//Convert.ToInt64(UcAgentVM.wAgentCodeIn),
                    wStatus = wIsExpiry,
                    wType = wType,//FileType.DOC.ToString(),
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wCategory = wCategory,
                    wDesc = wDesc,
                    wDocExt = wFileExtension,
                    wDocName = wFileName,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wSysRemark = LoginInfo.wCompNo.ToString()
                });

                SetDocumentRp _rtn = new SetDocumentRp();
                SetDocumentRt rt = new SetDocumentRt() {
                    bActionType = PageActionType == ActionType.UPDATE || PageActionType == ActionType.INSERT ? 'I' : PageActionType == ActionType.EDIT && !isNewFile ? 'U' : 'D',
                    pDocumentModel = agentDocLst.ToArray(),
                    pByteFile = wByteFile,
                    bMainCompNo = LoginInfo.wCompMainNo
                };
                _rtn = await __repository.SetDocumentAsync(rt);
                if (PageActionType == ActionType.EDIT && isNewFile) {
                    rt = new SetDocumentRt() {
                        bActionType = 'I',
                        pDocumentModel = agentDocLst.ToArray(),
                        pByteFile = wByteFile,
                        bMainCompNo = LoginInfo.wCompMainNo
                    };
                    _rtn = await __repository.SetDocumentAsync(rt);
                }
                if (_rtn.ErrCode == 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }
    }
}