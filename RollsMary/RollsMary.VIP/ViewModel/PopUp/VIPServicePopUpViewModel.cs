

using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Service;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.VIP.ViewModel.PopUp {
    public class VIPServicePopUpViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {


            _UcAgentVM.Cleanup();
            _UcStaffVM.Cleanup();

            base.Cleanup();

            /*****一定要加***********************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<VIPServicePopUpViewModel>(TypeKey);
            /************************************************/
        }

        private IVIPRepository __repository;

        public VIPServicePopUpViewModel(IVIPRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {


            FunctionCd = ViewModelCode.VIPSERVICEPOP;
            ModuleTitle = Lang.typeVIPSERVICEPOP_Core;
            TitleName = Lang.typeVIPSERVICEPOP_Core;



            base.Set_ViewModel();
        }


        #region "get set properties"

        private GetVIPServiceListResult _VIPServiceListData;
        public GetVIPServiceListResult VIPServiceListData {
            get {
                if (_VIPServiceListData == null) {
                    _VIPServiceListData = new GetVIPServiceListResult();
                    _VIPServiceListData.PropertyChanged += __VIPServiceListData_PropertyChanged;
                }
                return _VIPServiceListData;
            }
            set { Set(() => VIPServiceListData, ref _VIPServiceListData, value); }
        }

        private ObservableCollection<mLookupModel> _TouchTypeOptLst;
        public ObservableCollection<mLookupModel> TouchTypeOptLst {
            get {

                return _TouchTypeOptLst;
            }
            set { Set(() => TouchTypeOptLst, ref _TouchTypeOptLst, value); }
        }

        private ObservableCollection<mLookupModel> _ServiceCategoryLst;
        public ObservableCollection<mLookupModel> ServiceCategoryLst {
            get {

                return _ServiceCategoryLst;
            }
            set { Set(() => ServiceCategoryLst, ref _ServiceCategoryLst, value); }
        }

        private ObservableCollection<mLookupModel> _ServiceSubCategoryLst;
        public ObservableCollection<mLookupModel> ServiceSubCategoryLst {
            get {

                return _ServiceSubCategoryLst;
            }
            set { Set(() => ServiceSubCategoryLst, ref _ServiceSubCategoryLst, value); }
        }

        private DataList<GetVIPServiceStaffListResult> _GetVIPServiceStaffLst;
        public DataList<GetVIPServiceStaffListResult> GetVIPServiceStaffLst {
            get {
                if (_GetVIPServiceStaffLst == null)
                    _GetVIPServiceStaffLst = new DataList<GetVIPServiceStaffListResult>();
                return _GetVIPServiceStaffLst;
            }
            set { Set(() => GetVIPServiceStaffLst, ref _GetVIPServiceStaffLst, value); }
        }



        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.VisAgentCodeText = Visibility.Collapsed;

                    _UcAgentVM.PropertyChanged += __ucAgentVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }

        private UcStaffViewModel _UcStaffVM;
        public UcStaffViewModel UcStaffVM {
            get {
                if (_UcStaffVM == null) {
                    _UcStaffVM = new UcStaffViewModel();
                    // _UcStaffVM.PropertyChanged += _UcStaffVM_PropertyChanged;
                }
                return _UcStaffVM;
            }
            set {
                Set(() => UcStaffVM, ref _UcStaffVM, value);
            }
        }

        private ICommand _RemoveUserCommand;
        public ICommand RemoveUserCommand {
            get {
                if (_RemoveUserCommand == null) {
                    _RemoveUserCommand = new RelayCommand<GetVIPServiceStaffListResult>((param) => RemoveUserCommandAction(param));
                }
                return _RemoveUserCommand;
            }
        }

        private ICommand __AddUsrCommand;
        public ICommand AddUsrCommand {
            get {
                if (__AddUsrCommand == null) {
                    __AddUsrCommand = new RelayCommand<object>((param) => AddUsrCommandAction());
                }
                return __AddUsrCommand;
            }
        }

        private ICommand __CancelCommand;
        public ICommand CancelCommand {
            get {
                if (__CancelCommand == null) {
                    __CancelCommand = new RelayCommand<object>((param) => OnCancel());
                }
                return __CancelCommand;
            }
        }

        private ICommand __ConfirmCommand;
        public ICommand ConfirmCommand {
            get {
                if (__ConfirmCommand == null) {
                    __ConfirmCommand = new RelayCommand<object>((param) => OnConfirm());
                }
                return __ConfirmCommand;
            }
        }




        #endregion


        public override void Preload() {
            InitControl();

            if (ParamIn.bActionType == ActionType.INSERT) {

                ModuleTitle = Lang.typeVIPSERVICEPOP_Add;
                TitleName = Lang.typeVIPSERVICEPOP_Add;
                VIPServiceListData.wStatus = 'P';
                VIPServiceListData.wInTouchType = TouchTypeOptLst.FirstOrDefault().wCode;
                VIPServiceListData.wServiceCategory = ServiceCategoryLst.FirstOrDefault().wCode;
                VIPServiceListData.wServiceSubCategory = ServiceSubCategoryLst.FirstOrDefault().wCode;
                VIPServiceListData.wCompNo = LoginInfo.wCompNo;
                VIPServiceListData.wIsCrossBorder = 'N';
                VIPServiceListData.wRemark = "";

            } else {
                VIPServiceListData = (GetVIPServiceListResult)(ParamIn.bData);
                UcAgentVM.wAgentCodeIn = VIPServiceListData.wAgentCodeIn;
                UcAgentVM.wIsEnabled = false;
                LoadStaffData();
            }

            base.Preload();
        }

        public void InitControl() {
            TouchTypeOptLst = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "TOUCH_TYPE").OrderBy(q => q.wSeqNo));
            ServiceCategoryLst = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "Serv_Catgy").OrderBy(q => q.wSeqNo));
            ServiceSubCategoryLst = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "Serv_SubCatgy" && x.wCode.Substring(0, 2) == ServiceCategoryLst.FirstOrDefault().wCode).OrderBy(q => q.wCode));
        }



        private void __ucAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                if (!string.IsNullOrEmpty(_UcAgentVM.wAgentCodeIn)) {

                    VIPServiceListData.wAgentCodeIn = _UcAgentVM.wAgentCodeIn;
                }
            }

        }

        private void __VIPServiceListData_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wServiceCategory") {
                ServiceSubCategoryLst = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "Serv_SubCatgy" && x.wCode.Substring(0, 2) == VIPServiceListData.wServiceCategory).OrderBy(q => q.wCode));
                VIPServiceListData.wServiceSubCategory = ServiceSubCategoryLst.FirstOrDefault().wCode;
            }

        }


        private async void LoadStaffData() {

            try {
                IsBusy = true;

                GetVIPServiceStaffListRt _rt = new GetVIPServiceStaffListRt() {
                    pTableRowId = VIPServiceListData.RowID,
                    pTableName = "eVIPService"

                };


                GetVIPServiceStaffListRp _rp = await __repository.GetVIPServiceStaffListAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {

                        GetVIPServiceStaffLst = new DataList<GetVIPServiceStaffListResult>(_rp.wLst);
                    } else {
                        GetVIPServiceStaffLst = new DataList<GetVIPServiceStaffListResult>();
                    }

                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }


        private void RemoveUserCommandAction(GetVIPServiceStaffListResult pRecord) {
            try {
                GetVIPServiceStaffLst.Remove(pRecord);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void AddUsrCommandAction() {
            if (UcStaffVM != null && !GetVIPServiceStaffLst.Where(x => x.wUsrRID == UcStaffVM.UsrData.RowID).Any()) {
                GetVIPServiceStaffLst.Add(new GetVIPServiceStaffListResult() {
                    wUsrRID = UcStaffVM.UsrData.RowID,
                    wUsrId = UcStaffVM.UsrData.wUsrId,
                    RowID = 0,
                    wTableRid = VIPServiceListData.RowID ?? 0,
                    wCName = UcStaffVM.UsrData.wCName,
                    wTableName = "eVIPService",
                    wTitle = UcStaffVM.UsrData.wTitle

                });
            }
        }

        private void OnCancel() {

            PopupClose(false);
        }

        private void OnConfirm() { }

        private void SaveData() {

            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                return;
            }

            if (GetVIPServiceStaffLst.Count() == 0) {
                return;
            }



        }


    }
}
