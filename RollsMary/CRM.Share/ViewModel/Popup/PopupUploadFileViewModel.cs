using CRM.Share.Service;
using CRM.Share.ShareService;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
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
using System.Threading.Tasks;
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

        private FileStream _fs;
        private ShareRepository __repository = new ShareRepository();
        private UploadFileModel __oldObject = new UploadFileModel();

        #region PUBLIC PROPERTY
        public string wRefTable { get; set; }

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

        private byte[] __wByteFile;
        public byte[] wByteFile {
            get { return __wByteFile; }
            set { Set(() => wByteFile, ref __wByteFile, value); }
        }

        private string __wFileName;
        public string wFileName {
            get { return __wFileName; }
            set { Set(() => wFileName, ref __wFileName, value); }
        }

        private string __wFileExtension;
        public string wFileExtension {
            get { return __wFileExtension; }
            set { Set(() => wFileExtension, ref __wFileExtension, value); }
        }

        private string __wFilePath;
        public string wFilePath {
            get { return __wFilePath; }
            set { Set(() => wFilePath, ref __wFilePath, value); }
        }

        private string __wDesc;
        public string wDesc {
            get { return __wDesc; }
            set { Set(() => wDesc, ref __wDesc, value); }
        }

        private string __wCategory;
        public string wCategory {
            get { return __wCategory; }
            set { Set(() => wCategory, ref __wCategory, value); }
        }

        private long __RowID;
        public long RowID {
            get { return __RowID; }
            set { Set(() => RowID, ref __RowID, value); }
        }

        private char __wIsExpiry;
        public char wIsExpiry {
            get { return __wIsExpiry; }
            set { Set(() => wIsExpiry, ref __wIsExpiry, value); }
        }

        private bool __isNewFile;
        public bool isNewFile {
            get { return __isNewFile; }
            set { Set(() => isNewFile, ref __isNewFile, value); }
        }

        private string __wType;
        public string wType {
            get { return __wType; }
            set { Set(() => wType, ref __wType, value); }
        }

        private bool __IsEdit;
        public bool IsEdit {
            get { return __IsEdit; }
            set { Set(() => IsEdit, ref __IsEdit, value); }
        }

        private string __wBPlayRefNo;
        public string wBPlayRefNo {
            get { return __wBPlayRefNo; }
            set { Set(() => wBPlayRefNo, ref __wBPlayRefNo, value); }
        }


        private List<Option> __DocumentTypeLst;
        public List<Option> DocumentTypeLst {
            get { return __DocumentTypeLst; }
            set { Set(() => DocumentTypeLst, ref __DocumentTypeLst, value); }
        }
        #endregion

        private ICommand __uploadFileCommand;
        public ICommand UploadFileCommand {
            get { return __uploadFileCommand ?? (__uploadFileCommand = new RelayCommand(OnUploadFileCommand)); }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPUPLOADFILE;
            ModuleTitle = Lang.txtUploadFile;

            base.Set_ViewModel();
        }

        public override void Preload() {
            var file = ParamIn as UploadFileModel;

            if (file != null) {
                if (file.wRefTable == "eContactTran") {
                    FunctionCd = ViewModelCode.CONTACTPOPUPUPLOADFILE;
                } else if (file.wRefTable == "eBooking") {
                    FunctionCd = ViewModelCode.BOOKINGPOPUPUPLOADFILE;
                }
                base.Set_ViewModel();
                Messenger.Default.Send(new ReinitializeCommandStateMessage());
            }
            UcAgentVM.wAgentCodeIn = file.wRefRID; // ??
            wFilePath = file.wFile;
            wDesc = file.wDesc;
            wCategory = file.wCategory;
            RowID = file.RowID;
            wIsExpiry = file.wStatus;
            wType = PageActionType == ActionType.INSERT ? "DOC" : (file.wType);
            wFileName = file.wFileName;
            wFileExtension = file.wFileExt;
            wBPlayRefNo = file.wRefNo;
            wRefTable = file.wRefTable;

            Set_CommandEnable(CommandLst.DelCommand, false, true);

            DocumentTypeLst = RollsMary.Share.Global.OptionLst.DocumentTypeLst.Options.Where(q => file.pShowType.ToString().Replace(" ", "").Split(',').Contains(q.Key)).ToList();
            if (string.IsNullOrEmpty(wType))
                wType = DocumentTypeLst.FirstOrDefault().Key;

            IsEdit = PageActionType == ActionType.EDIT;//disable checkbox when insert

            __oldObject.wType = wType;
            __oldObject.wDesc = wDesc;
            __oldObject.wFile = wFilePath;
        }

        private void OnUploadFileCommand() {
            OpenFileDialog _fileDialog = new OpenFileDialog();
            //_fileDialog.Filter = "Image files (*.jpg)|*.jpg";
            var ret = _fileDialog.ShowDialog();
            if (ret != null && ret.Value) {
                _fs = File.OpenRead(_fileDialog.FileName);
                byte[] _bytes = File.ReadAllBytes(_fileDialog.FileName);
                wByteFile = _bytes;
                wFileName = Path.GetFileNameWithoutExtension(_fileDialog.FileName);
                wFileExtension = Path.GetExtension(_fileDialog.FileName);
                wFileExtension = wFileExtension.Trim('.');
                wFilePath = Path.GetFullPath(_fileDialog.FileName);
                isNewFile = true;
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
            if (__oldObject.wType != wType) {
                IsDirty = true;
            } else if (__oldObject.wDesc != wDesc) {
                IsDirty = true;
            } else if (__oldObject.wFile != wFilePath) {
                IsDirty = true;
            } else {
                IsDirty = false;
            }

            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(wFilePath)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.global_txtFilePath));
                return false;
            }
            return base.Before_SaveCommand();
        }

        private void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                //ContactResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                //ContactResult.wContactPersonRID = -1;
                //Load_ContactPerson(ContactResult.wAgentCodeIn);
            }
        }

        private async void SaveFile() {
            // 不允許同時進行多次保存
            if (this.IsBusy)
                return;

            try {
                this.IsBusy = true;

                var agentDocLst = new[] {
                    new GetDocumentByRowID_ShareResult() {
                        RowID = RowID,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCompNo = LoginInfo.wCompNo,
                        wRefTable = wRefTable,
                        wRefRID = Convert.ToInt64(((UploadFileModel)ParamIn).wRefRID),
                        wStatus = wIsExpiry,
                        wType = wType,
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wCategory = wCategory,
                        wDesc = string.IsNullOrEmpty(wDesc) ? string.Empty : wDesc,
                        wDocExt = wFileExtension,
                        wDocName = wFileName,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wSysRemark = LoginInfo.wCompNo.ToString()
                    }
                };

                var rt = new SetDocument_ShareRt() {
                    bActionType = PageActionType == ActionType.INSERT ? 'I' : PageActionType == ActionType.EDIT && !isNewFile ? 'U' : 'D',
                    pDocumentModel = agentDocLst,
                    pByteFile = wByteFile,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Factory.StartNew(() => __repository.SetDocument(rt));
                if (PageActionType == ActionType.EDIT && isNewFile) {
                    rt = new SetDocument_ShareRt() {
                        bActionType = 'I',
                        pDocumentModel = agentDocLst,
                        pByteFile = wByteFile,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rp = await Task.Factory.StartNew(() => __repository.SetDocument(rt));
                }

                if (_rp.ErrCode == 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                }
            } catch { } finally {
                this.IsBusy = false;
            }
        }
    }
}