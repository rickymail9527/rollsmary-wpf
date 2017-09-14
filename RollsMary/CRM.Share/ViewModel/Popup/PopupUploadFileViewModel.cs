using CRM.Share.ShareService;
using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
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

namespace CRM.Share.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupUploadFileViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_ucAgentVM != null) {
                _ucAgentVM.PropertyChanged -= _UcAgentVM_PropertyChanged;
                _ucAgentVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupUploadFileViewModel>(TypeKey);
            /**************************************************************/
        }

        public Service.ShareRepository __repository = new Service.ShareRepository();
        private UploadFileModel _oldObject = new UploadFileModel();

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
            wType = PageActionType == ActionType.INSERT ? "DOC" : (((UploadFileModel)ParamIn).wType);
            wFileName = (((UploadFileModel)ParamIn).wFileName);
            wFileExtension = (((UploadFileModel)ParamIn).wFileExt);
            wBPlayRefNo = (((UploadFileModel)ParamIn).wRefNo);

            wRefTable = (((UploadFileModel)ParamIn).wRefTable);
            Set_CommandEnable(CommandLst.DelCommand, false, true);
            DocumentTypeLst = RollsMary.Share.Global.OptionLst.DocumentTypeLst.Options.Where(q => ((UploadFileModel)ParamIn).pShowType.ToString().Replace(" ", "").Split(',').Contains(q.Key)).ToList();
            _oldObject.wType = wType;
            _oldObject.wDesc = wDesc;
            _oldObject.wFile = wFilePath;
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
            SaveFile();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            PageActionType = ActionType.DELETE;
            SaveFile();
            base.Run_DelCommand();
        }

        public override bool Before_CloseCommand() {
            if (_oldObject.wType != wType) {
                IsDirty = true;
                return base.Before_CloseCommand();
            } else if (_oldObject.wDesc != wDesc) {
                IsDirty = true;
                return base.Before_CloseCommand();
            } else if (_oldObject.wFile != wFilePath) {
                IsDirty = true;
                return base.Before_CloseCommand();
            } else {
                IsDirty = false;
            }
            return base.Before_CloseCommand();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(wFilePath)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.global_txtFilePath));
                return false;
            }
            return base.Before_SaveCommand();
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

        private List<Option> __DocumentTypeLst;
        public List<Option> DocumentTypeLst { get { return __DocumentTypeLst; } set { Set(() => DocumentTypeLst, ref __DocumentTypeLst, value); } }

        private void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                //ContactResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                //ContactResult.wContactPersonRID = -1;
                //Load_ContactPerson(ContactResult.wAgentCodeIn);
            }
        }

        private void LoadData() {
        }

        private async void SaveFile() {
            List<GetDocumentByRowID_ShareResult> agentDocLst = new List<GetDocumentByRowID_ShareResult>();
            agentDocLst.Add(new GetDocumentByRowID_ShareResult() {
                RowID = RowID,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wCompNo = LoginInfo.wCompNo,
                wRefTable = wRefTable,
                wRefRID = Convert.ToInt64(((UploadFileModel)ParamIn).wRefRID),//Convert.ToInt64(UcAgentVM.wAgentCodeIn),
                wStatus = wIsExpiry,
                wType = wType,//FileType.DOC.ToString(),
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wCategory = wCategory,
                wDesc = string.IsNullOrEmpty(wDesc) ? string.Empty : wDesc,
                wDocExt = wFileExtension,
                wDocName = wFileName,
                wUpdBy = base.UpdateUserRid ?? 0,
                wSysRemark = LoginInfo.wCompNo.ToString()
            });

            SetDocument_ShareRp _rtn = new SetDocument_ShareRp();
            SetDocument_ShareRt rt = new SetDocument_ShareRt() {
                bActionType = PageActionType == ActionType.INSERT ? 'I' : PageActionType == ActionType.EDIT && !isNewFile ? 'U' : 'D',
                pDocumentModel = agentDocLst.ToArray(),
                pByteFile = wByteFile,
                bMainCompNo = LoginInfo.wCompMainNo
            };
            _rtn = await __repository.SetDocumentAsync(rt);
            if (PageActionType == ActionType.EDIT && isNewFile) {
                rt = new SetDocument_ShareRt() {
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
        }
    }
}