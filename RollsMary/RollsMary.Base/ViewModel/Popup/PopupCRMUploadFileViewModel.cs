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
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupCRMUploadFileViewModel : ViewModelBase {

        #region Clean up
        //Cleanup Action
        public override void Cleanup() {

            if (_ucAgentVM != null) {
                _ucAgentVM = null;
            }

            if (_ucUserVM_AccompaniedBy != null) {
                _ucUserVM_AccompaniedBy.PropertyChanged -= _ucUserVM_AccompaniedBy_PropertyChanged;
                _ucUserVM_AccompaniedBy = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupCRMUploadFileViewModel>(TypeKey);
        }
        #endregion

        public Service.BaseRepository __repository = new Service.BaseRepository();
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPCRMUPLOADFILE;
            ModuleTitle = Lang.txtUploadFile;
            base.Set_ViewModel();
        }

        private GetDocumentByRowIDResult _GetDocumentByRowIDData;
        public GetDocumentByRowIDResult GetDocumentByRowIDData {
            get { return _GetDocumentByRowIDData; }
            set { Set(() => GetDocumentByRowIDData, ref _GetDocumentByRowIDData, value); }
        }


        public override void Preload() {
            Set_CommandEnable(CommandLst.ExportCommand, false);
            if (ParamIn.bFunctionCd == ViewModelCode.AGENTDTL && ParamIn.bActionType == ActionType.INSERT) {
                UcAgentVM.wAgentCodeIn = (((CRMUploadFileModel)ParamIn).wRefRID);
                wFilePath = "";
                wDesc = "";
                wCategory = "AGENT";
                RowID = 0;
                wIsExpiry = 'A';
                wType = "";
                wFileName = "";
                wFileExtension = "";
                wBPlayRefNo = "";
                wRefTable = "";
                wByteFile = null;
                List<Option> _optLst = new List<Option>();
                foreach (var item in SysInfo.mCRMDBLookup.Where(x => x.wType == "SIX_CONTRACTS").ToList()) {
                    _optLst.Add(new Option() { Title = item.wTitle, Key = item.wType + "_" + item.wCode });
                }
                DocumentTypeLst = _optLst;
                UcDateVM.wDate = DateTime.UtcNow.AddHours(8).Date;
                IsVisFilePath = Visibility.Visible;

            } else if (ParamIn.bActionType == ActionType.EDIT) {
                UcUserVM_AccompaniedBy.SetUsrData((((CRMUploadFileModel)ParamIn).wAccompaniedBy));
                UcAgentVM.wAgentCodeIn = (((CRMUploadFileModel)ParamIn).wRefRID);
                //wFilePath = (((CRMUploadFileModel)ParamIn).wFile);
                wDesc = (((CRMUploadFileModel)ParamIn).wDesc);
                wCategory = (((CRMUploadFileModel)ParamIn).wCategory);
                RowID = (((CRMUploadFileModel)ParamIn).RowID);
                wIsExpiry = (((CRMUploadFileModel)ParamIn).wStatus);
                wType = (((CRMUploadFileModel)ParamIn).wType);
                //wFileName = (((CRMUploadFileModel)ParamIn).wFileName);
                //wFileExtension = (((CRMUploadFileModel)ParamIn).wFileExt);
                wBPlayRefNo = (((CRMUploadFileModel)ParamIn).wRefNo);
                wRefTable = (((CRMUploadFileModel)ParamIn).wRefTable);
                wDocumentRid = (((CRMUploadFileModel)ParamIn).wDocumentRid);
                wByteFile = (((CRMUploadFileModel)ParamIn).wByteFile);
                DocumentTypeLst = ((CRMUploadFileModel)ParamIn).pShowType.ToList();
                UcDateVM.wDate = (((CRMUploadFileModel)ParamIn).wCompleteDt);
                wAgentCodeIn = (((CRMUploadFileModel)ParamIn).wRefRID);
                wFilePath = (((CRMUploadFileModel)ParamIn).wFileName) + "." + (((CRMUploadFileModel)ParamIn).wFileExt);

                IsVisFilePath = Visibility.Visible;
                GetDocumentByRowIDRp _rp = __repository.GetDocumentByRowID(new GetDocumentByRowIDRt() { pAgentCodeIn = wAgentCodeIn, pRowID = wDocumentRid });
                if (_rp != null && _rp.wLst.Count() > 0) {
                    GetDocumentByRowIDData = _rp.wLst.FirstOrDefault();
                    wFileName = GetDocumentByRowIDData.wDocName;
                    wFileExtension = GetDocumentByRowIDData.wDocExt;
                }
            } else {
                IsVisFilePath = Visibility.Visible;
                UcAgentVM.wAgentCodeIn = (((CRMUploadFileModel)ParamIn).wRefRID);
                wFilePath = (((CRMUploadFileModel)ParamIn).wFile);
                wDesc = (((CRMUploadFileModel)ParamIn).wDesc);
                wCategory = (((CRMUploadFileModel)ParamIn).wCategory);
                RowID = (((CRMUploadFileModel)ParamIn).RowID);
                wIsExpiry = (((CRMUploadFileModel)ParamIn).wStatus);
                wType = (((CRMUploadFileModel)ParamIn).wType);
                wFileName = (((CRMUploadFileModel)ParamIn).wFileName);
                wFileExtension = (((CRMUploadFileModel)ParamIn).wFileExt);
                wBPlayRefNo = (((CRMUploadFileModel)ParamIn).wRefNo);

                wRefTable = (((CRMUploadFileModel)ParamIn).wRefTable);
                wByteFile = (((CRMUploadFileModel)ParamIn).wByteFile);
                DocumentTypeLst = ((CRMUploadFileModel)ParamIn).pShowType.ToList();
                UcDateVM.wDate = DateTime.UtcNow.AddHours(8).Date;
            }
            Set_CommandEnable(CommandLst.DelCommand, false, true);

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
        private long _wDocumentRid = 0;
        private string _wAgentCodeIn;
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
                        if (pActionType == "INSERT" || pActionType == "EDIT") {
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

        public long wDocumentRid {
            get { return _wDocumentRid; }
            set {
                Set(() => wDocumentRid, ref _wDocumentRid, value);
            }
        }

        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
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

        public PopupCRMUploadFileViewModel() {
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

        private UcUserViewModel _ucUserVM_AccompaniedBy;
        public UcUserViewModel UcUserVM_AccompaniedBy {
            get {
                if (_ucUserVM_AccompaniedBy == null) {
                    _ucUserVM_AccompaniedBy = new UcUserViewModel();
                    _ucUserVM_AccompaniedBy.PropertyChanged += _ucUserVM_AccompaniedBy_PropertyChanged;
                }
                return _ucUserVM_AccompaniedBy;
            }
        }


        private UcDateViewModel __ucDateVM;
        public UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (__ucDateVM == null) {
                    __ucDateVM = new UcDateViewModel();
                    __ucDateVM.IsShowDate = true;
                    __ucDateVM.IsShowTime = false;
                    __ucDateVM.wDateText = Lang.wCompleteDatetime;
                }
                return __ucDateVM;
            }
        }


        private Visibility _IsVisFilePath = Visibility.Visible;
        public Visibility IsVisFilePath { get { return _IsVisFilePath; } set { Set(() => IsVisFilePath, ref _IsVisFilePath, value); } }

        private List<Share.Models.Option> __DocumentTypeLst;
        private object _UcAgentVM;

        public List<Share.Models.Option> DocumentTypeLst { get { return __DocumentTypeLst; } set { Set(() => DocumentTypeLst, ref __DocumentTypeLst, value); } }

        void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                //ContactResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                //ContactResult.wContactPersonRID = -1;
                //Load_ContactPerson(ContactResult.wAgentCodeIn);
            }
        }

        void _ucUserVM_AccompaniedBy_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

        }

        public override bool Before_SaveCommand() {
            if (UcUserVM_AccompaniedBy.UsrData == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAccompaniedBy)));
                return false;
            } else if (UcDateVM.wDate == null || ((DateTime)UcDateVM.wDate).Year <= 2000) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCompleteDatetime)));
                return false;
            } else if (!IsEdit && string.IsNullOrEmpty(wFilePath)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.global_txtFilePath)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        private async void SaveFile() {
            try {
                List<GetDocumentResult> agentDocLst = new List<GetDocumentResult>();
                if (IsEdit) {
                    agentDocLst.Add(new GetDocumentResult() {
                        RowID = GetDocumentByRowIDData.RowID,
                        wCageCodeIn = GetDocumentByRowIDData.wCageCodeIn,
                        wCompNo = GetDocumentByRowIDData.wCompNo,
                        wRefTable = GetDocumentByRowIDData.wRefTable,
                        wRefRID = GetDocumentByRowIDData.wRefRID,
                        wStatus = wIsExpiry,
                        wType = wType,
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wCategory = GetDocumentByRowIDData.wCategory,
                        wDesc = wDesc,
                        wDocExt = wFileExtension,
                        wDocName = wFileName,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wSysRemark = LoginInfo.wCompNo.ToString()
                    });
                } else {
                    agentDocLst.Add(new GetDocumentResult() {
                        RowID = 0,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCompNo = LoginInfo.wCompNo,
                        wRefTable = wRefTable,
                        wRefRID = Convert.ToInt64(((CRMUploadFileModel)ParamIn).wRefRID),//Convert.ToInt64(UcAgentVM.wAgentCodeIn),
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
                }

                List<GetAgentContractResult> agentContractLst = new List<GetAgentContractResult>();
                //long _agentCodein = 0;
                agentContractLst.Add(new GetAgentContractResult() {
                    RowID = RowID,
                    wAgentCodeIn = ((CRMUploadFileModel)ParamIn).wRefRID,
                    wAccompaniedBy = UcUserVM_AccompaniedBy.UsrData.RowID,
                    wCompleteDt = (DateTime)UcDateVM.wDate,
                    wStatus = wIsExpiry,
                    wContractType = wType,
                    wDocumentRid = IsEdit ? GetDocumentByRowIDData.RowID : 0,
                    wCrtBy = (long)base.UpdateUserRid,
                    wCrtDt = DateTime.UtcNow.AddHours(8),
                    wUpdBy = (long)base.UpdateUserRid,
                    wUpdDt = DateTime.UtcNow.AddHours(8)
                });

                SetDocumentWithAgentContractRp _rtn = new SetDocumentWithAgentContractRp();
                SetDocumentWithAgentContractRt rt = new SetDocumentWithAgentContractRt() {
                    bActionType = PageActionType == ActionType.UPDATE || PageActionType == ActionType.INSERT ? 'I' : PageActionType == ActionType.EDIT && !isNewFile ? 'U' : 'D',
                    pDocumentModel = agentDocLst.ToArray(),
                    pByteFile = wByteFile,
                    pAgentContractModel = agentContractLst.ToArray(),
                    bMainCompNo = LoginInfo.wCompMainNo
                };
                _rtn = await __repository.SetDocumentWithAgentContractAsync(rt);
                if (PageActionType == ActionType.EDIT && isNewFile) {
                    rt = new SetDocumentWithAgentContractRt() {
                        bActionType = 'I',
                        pDocumentModel = agentDocLst.ToArray(),
                        pByteFile = wByteFile,
                        pAgentContractModel = agentContractLst.ToArray(),
                        bMainCompNo = LoginInfo.wCompMainNo
                    };
                    _rtn = await __repository.SetDocumentWithAgentContractAsync(rt);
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