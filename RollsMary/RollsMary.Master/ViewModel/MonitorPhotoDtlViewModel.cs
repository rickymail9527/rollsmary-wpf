using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class MonitorPhotoDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MonitorPhotoDtlViewModel>(TypeKey);
        }

        #region properties

        private IMasterRepository __repository;
        private long? __rowid;

        #endregion properties

        #region constructor

        public MonitorPhotoDtlViewModel() {
            __repository = new MasterRepository();
        }

        #endregion constructor

        #region getter and setter

        private UcPhotoViewModel _UcPhotoVM;
        public UcPhotoViewModel UcPhotoVM {
            get {
                if (_UcPhotoVM == null) {
                    _UcPhotoVM = new UcPhotoViewModel(null, "RollingMonitor", "eDocument", null, "RollingMonitor");
                    _UcPhotoVM.PropertyChanged += _UcPhotoVM_PropertyChanged;
                }
                return _UcPhotoVM;
            }
        }

        private GetDocumentByIdResult _PhotoResult;
        public GetDocumentByIdResult PhotoResult { get { return _PhotoResult; } set { Set(() => PhotoResult, ref _PhotoResult, value); } }

        private ObservableCollection<Option> _CompanyLst;
        public ObservableCollection<Option> CompanyLst { get { return _CompanyLst; } set { Set(() => CompanyLst, ref _CompanyLst, value); } }

        #endregion getter and setter

        #region ICommand
        private ICommand _selectAllCommand;
        public ICommand SelectAllCommand {
            get {
                if (_selectAllCommand == null) {
                    _selectAllCommand = new RelayCommand(OnSelectAllCommand);
                }
                return _selectAllCommand;
            }
        }

        private ICommand _unSelectAllCommand;
        public ICommand UnSelectAllCommand {
            get {
                if (_unSelectAllCommand == null) {
                    _unSelectAllCommand = new RelayCommand(OnUnSelectAllCommand);
                }
                return _unSelectAllCommand;
            }
        }

        #endregion ICommand

        #region public functions

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.MONITORPHOTODTL;
        }

        public override void Preload() {
            if (ParamIn != null) {
                __rowid = ParamIn.bRowID;
                PageActionType = ParamIn.bActionType;
            }
            SetDtlTitleName(Lang.txtMonitorPhoto);
            //@@ModuleTitle = TitleName;
            LoadData();
            base.Preload();
        }

        public override bool Before_DelCommand() {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel) == MessageBoxResult.OK) {
                return true;
            }
            return false;
        }

        public override void Run_DelCommand() {
            SetDocumentRt _rt = new SetDocumentRt() {
                bActionType = 'D',
                pDocumentModel = new GetDocumentByIdResult[] { PhotoResult },
                bMainCompNo = LoginInfo.wCompNo
            };
            SaveData(_rt);
        }

        public override bool Before_SaveCommand() {
            PhotoResult.wSysRemark = String.Join(",", CompanyLst.Where(e => e.IsSelected).Select(e => e.Key));
            if (UcPhotoVM.wBytePhoto == null) {
                ShowMessage(DialogType.Caution, Lang.txtMsgPhotoError);
                return false;
            }

            PhotoResult.wCompNo = LoginInfo.wCompNo;
            PhotoResult.wCageCodeIn = LoginInfo.wCageCodeIn;
            PhotoResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            PhotoResult.wUpdBy = base.UpdateUserRid ?? 0;
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SetDocumentRt _rt = new SetDocumentRt() {
                bActionType = PageActionType == ActionType.INSERT ? 'I' : 'U',
                pDocumentModel = new GetDocumentByIdResult[] { PhotoResult },
                bMainCompNo = LoginInfo.wCompNo,
                pByteFile = UcPhotoVM.wBytePhoto
            };
            SaveData(_rt);
        }

        #endregion public functions

        #region private functions

        private async void LoadData() {
            if (PageActionType == ActionType.INSERT) {
                PhotoResult = new GetDocumentByIdResult() {
                    wType = "RollingMonitor",
                    wRefTable = "eDocument",
                    wCategory = "RollingMonitor",
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wStatus = 'A',
                    wRefRID = DateTime.Now.Ticks
                };
                Set_CommandEnable(CommandLst.DelCommand, false);
            } else {
                GetDocumentByIdRp _rp = await __repository.GetDocumentById(__rowid ?? 0);
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    PhotoResult = _rp.wLst.FirstOrDefault();
                    UcPhotoVM.wRefRID = PhotoResult.wRefRID;
                } else if (_rp.msg != "OK")
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
            _UcPhotoVM.PropertyChanged += _UcPhotoVM_PropertyChanged;
            string[] _comps = (PhotoResult.wSysRemark ?? "").Split(',');
            CompanyLst = new ObservableCollection<Option>();
            foreach (var comp in Share.Global.OptionLst.CompanyLst.Options.Where(e => e.Key != "0")) {
                bool _isSelected = (_comps.Contains(comp.Key)) ? true : false;
                Option _com = new Option() { Key = comp.Key, Title = comp.Title, IsSelected = _isSelected };
                CompanyLst.Add(_com);
            }
        }

        private async void SaveData(SetDocumentRt _rt) {
            SetBaseRp _u = await __repository.SetDocument(_rt);
            if (_u.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        void _UcPhotoVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (UcPhotoVM.wPhoto != null && UcPhotoVM.wFileName != null) {
                PhotoResult.wDocExt = UcPhotoVM.wFileExt;
                PhotoResult.wDocName = UcPhotoVM.wFileName;
                //上傳新圖片之後更改wRefRID,用此來標識照片是否修改過
                PhotoResult.wRefRID = DateTime.Now.Ticks;
            }
        }

        private void OnSelectAllCommand() {
            if (CompanyLst != null) {
                CompanyLst.ToList().ForEach(e => e.IsSelected = true);
            }
        }

        private void OnUnSelectAllCommand() {
            if (CompanyLst != null) {
                CompanyLst.ToList().ForEach(e => e.IsSelected = false);
            }
        }
        #endregion
    }

}
