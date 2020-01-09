
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Service;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.VIP.ViewModel.PopUp {
    public class VIPServicePopUpViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {


            _UcAgentVM.Cleanup();
            _UcStaffVM.Cleanup();

            if (__AuthCB != null) {
                __AuthCB.Cleanup();
            }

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

        private GetVIPServiceResult _VIPServiceData;
        public GetVIPServiceResult VIPServiceData {
            get {
                if (_VIPServiceData == null) {
                    _VIPServiceData = new GetVIPServiceResult();
                    _VIPServiceData.PropertyChanged += __VIPServiceData_PropertyChanged;
                }
                return _VIPServiceData;
            }
            set { Set(() => VIPServiceData, ref _VIPServiceData, value); }
        }

        private GetVIPServiceResult _VIPServiceData_Org;
        public GetVIPServiceResult VIPServiceData_Org {
            get {
                if (_VIPServiceData_Org == null) {
                    _VIPServiceData_Org = new GetVIPServiceResult();
                }
                return _VIPServiceData_Org;
            }
            set { Set(() => VIPServiceData_Org, ref _VIPServiceData_Org, value); }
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

        private ObservableCollection<GetVIPServiceStaffResult> _GetVIPServiceStaffLst;
        public ObservableCollection<GetVIPServiceStaffResult> GetVIPServiceStaffLst {
            get {
                if (_GetVIPServiceStaffLst == null)
                    _GetVIPServiceStaffLst = new ObservableCollection<GetVIPServiceStaffResult>();
                return _GetVIPServiceStaffLst;
            }
            set {
                Set(() => GetVIPServiceStaffLst, ref _GetVIPServiceStaffLst, value);
                RaisePropertyChanged("GetVIPServiceStaffLst");
            }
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

        //private UcStaffViewModel _UcStaffVM;
        //public UcStaffViewModel UcStaffVM {
        //    get {
        //        if (_UcStaffVM == null) {
        //            _UcStaffVM = new UcStaffViewModel();
        //            // _UcStaffVM.PropertyChanged += _UcStaffVM_PropertyChanged;
        //        }
        //        return _UcStaffVM;
        //    }
        //    set {
        //        Set(() => UcStaffVM, ref _UcStaffVM, value);
        //    }
        //}

        private UcUserViewModel _UcStaffVM;
        public UcUserViewModel UcStaffVM {
            get {
                if (_UcStaffVM == null) {
                    _UcStaffVM = new UcUserViewModel();
                    // _UcStaffVM.PropertyChanged += _UcStaffVM_PropertyChanged;
                    UcStaffVM.wDeptFilter = "HOUSEKEEPER";
                    //UcStaffVM.UsrDataLst = UcStaffVM.UsrDataLst.Where(a => a.wDept == "HOUSEKEEPER").ToList();
                    //UcStaffVM.UsrDataFullLst = UcStaffVM.UsrDataFullLst.Where(a => a.wDept == "HOUSEKEEPER").ToList();
                }
                return _UcStaffVM;
            }
            set {
                Set(() => UcStaffVM, ref _UcStaffVM, value);
            }
        }

        private UcListV2ViewModel __AuthCB;
        public UcListV2ViewModel AuthCB {
            get {
                if (__AuthCB == null) {
                    __AuthCB = new UcListV2ViewModel() {
                        ItemList = Share.Global.OptionLst.VIPAuthIdentityOptLst.Options,
                        ShowType = UcListShowType.ComboCheckBox,
                        ItemListName = Lang.txtIdentityMultiChoice + ":",
                        SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                        IsShowText = true

                    };

                    // __ServiceChoiceCB.SelectedItem = __ServiceChoiceCB.ItemList[0];
                }
                if (__AuthCB != null) {
                    __AuthCB.PropertyChanged -= __AuthCB_PropertyChanged;
                    __AuthCB.PropertyChanged += __AuthCB_PropertyChanged;
                }

                return __AuthCB;

            }
            //set { Set(() => ServiceChoiceCB, ref __ServiceChoiceCB, value); }
        }

        private UcDateViewModel __UcDateVM = null;
        public UcDateViewModel UcDateVM {
            get {
                if (__UcDateVM == null) {
                    __UcDateVM = new UcDateViewModel();
                    __UcDateVM.IsShowDate = true;
                    __UcDateVM.IsShowTime = true;
                    __UcDateVM.IsShowYear = false;
                    __UcDateVM.IsShowYearMth = false;
                    __UcDateVM.IsShowDateText = false;
                    __UcDateVM.wDate = DateTime.Now;
                    __UcDateVM.wTime = DateTime.Now;
                }

                return __UcDateVM;
            }
        }

        //private UcStaffViewModel _UcEnterStaffVM;
        //public UcStaffViewModel UcEnterStaffVM {
        //    get {
        //        if (_UcEnterStaffVM == null) {
        //            _UcEnterStaffVM = new UcStaffViewModel();
        //            // _UcStaffVM.PropertyChanged += _UcStaffVM_PropertyChanged;
        //        }
        //        return _UcEnterStaffVM;
        //    }
        //    set {
        //        Set(() => UcEnterStaffVM, ref _UcEnterStaffVM, value);
        //    }
        //}

        private UcUserViewModel _UcEnterStaffVM;
        public UcUserViewModel UcEnterStaffVM {
            get {
                if (_UcEnterStaffVM == null) {
                    _UcEnterStaffVM = new UcUserViewModel();
                    // _UcStaffVM.PropertyChanged += _UcStaffVM_PropertyChanged;
                }
                return _UcEnterStaffVM;
            }
            set {
                Set(() => UcEnterStaffVM, ref _UcEnterStaffVM, value);
            }
        }




        private void __AuthCB_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedItem":
                    if (sender != null && sender is UcListV2ViewModel) {
                        UcListV2ViewModel _m = (UcListV2ViewModel)sender;
                        __AuthCB.SelectItemStr = __AuthCB.SelectItemStr + "\n" + _m.SelectedItem;

                    }
                    break;
                default:
                    break;
            }
        }

        private ICommand _RemoveUserCommand;
        public ICommand RemoveUserCommand {
            get {
                if (_RemoveUserCommand == null) {
                    _RemoveUserCommand = new RelayCommand<GetVIPServiceStaffResult>((param) => RemoveUserCommandAction(param));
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

        private long? _DtlRowID = 0;
        public long? DtlRowID {
            get {

                return _DtlRowID;
            }
            set { Set(() => DtlRowID, ref _DtlRowID, value); }
        }


        private mLookupModel _EmptyMlookUpItem = new mLookupModel() {
            wCode = "",
            wTitle = ""
        };

        #endregion


        public override void Preload() {
            InitControl();

            if (ParamIn.bActionType == ActionType.INSERT) {

                ModuleTitle = Lang.typeVIPSERVICEPOP_Add;
                TitleName = Lang.typeVIPSERVICEPOP_Add;
                VIPServiceData.wStatus = 'P';
                //VIPServiceData.wInTouchType = TouchTypeOptLst.FirstOrDefault().wCode;
                VIPServiceData.wInTouchType = "";
                // VIPServiceData.wServiceCategory = ServiceCategoryLst.FirstOrDefault().wCode;
                VIPServiceData.wServiceCategory = "";

                if (ServiceSubCategoryLst.Count != 0) {
                    VIPServiceData.wServiceSubCategory = ServiceSubCategoryLst.FirstOrDefault().wCode;
                }
                VIPServiceData.wCompNo = LoginInfo.wCompNo;
                VIPServiceData.wIsCrossborder = 'N';
                VIPServiceData.wRemark = "";
                VIPServiceData.wIsAPI = 'N';
                VIPServiceData.wPublicIP = "";
                VIPServiceData.wLongitude = 0;
                VIPServiceData.wLatitude = 0;
                VIPServiceData.wRollTranNo = "";
                _DtlRowID = 0;

                VIPServiceData.wStatus = ' ';
                VIPServiceData.wCompNo = 0;
                VIPServiceData.wIsCrossborder = ' ';
                //VIPServiceData.

            } else {

                GetVIPServiceListResult listdata = (GetVIPServiceListResult)(ParamIn.bData);
                VIPServiceData.RowID = listdata.RowID ?? 0;
                VIPServiceData.wStatus = listdata.wStatus ?? 'P';
                VIPServiceData.wInTouchType = listdata.wInTouchType;
                VIPServiceData.wServiceCategory = listdata.wServiceCategory;
                VIPServiceData.wServiceSubCategory = listdata.wServiceSubCategory;
                VIPServiceData.wCompNo = listdata.wCompNo ?? LoginInfo.wCompNo;
                VIPServiceData.wIsCrossborder = listdata.wIsCrossBorder ?? 'N';
                VIPServiceData.wIsAPI = listdata.wIsAPI ?? 'N';
                VIPServiceData.wPublicIP = listdata.wPublicIP;
                VIPServiceData.wLongitude = listdata.wLongitude ?? 0;
                VIPServiceData.wLatitude = listdata.wLatitude ?? 0;
                VIPServiceData.wRollTranNo = listdata.wRollTranNo;
                VIPServiceData.wRemark = listdata.wRemark;
                UcAgentVM.wAgentCodeIn = listdata.wAgentCodeIn;
                UcAgentVM.wIsEnabled = false;
                _DtlRowID = listdata.wDtlRowID;
                LoadStaffData();

                //VIPServiceData_Org = VIPServiceData;

                VIPServiceData_Org.RowID = listdata.RowID ?? 0;
                VIPServiceData_Org.wStatus = listdata.wStatus ?? 'P';
                VIPServiceData_Org.wInTouchType = listdata.wInTouchType;
                VIPServiceData_Org.wServiceCategory = listdata.wServiceCategory;
                VIPServiceData_Org.wServiceSubCategory = listdata.wServiceSubCategory;
                VIPServiceData_Org.wCompNo = listdata.wCompNo ?? LoginInfo.wCompNo;
                VIPServiceData_Org.wIsCrossborder = listdata.wIsCrossBorder ?? 'N';
                VIPServiceData_Org.wIsAPI = listdata.wIsAPI ?? 'N';
                VIPServiceData_Org.wPublicIP = listdata.wPublicIP;
                VIPServiceData_Org.wLongitude = listdata.wLongitude ?? 0;
                VIPServiceData_Org.wLatitude = listdata.wLatitude ?? 0;
                VIPServiceData_Org.wRollTranNo = listdata.wRollTranNo;
                VIPServiceData_Org.wRemark = listdata.wRemark;

                //UcEnterStaffVM.wUsrRid = listdata.wUpdBy.ToString();

                UcEnterStaffVM.SetUsrData(listdata.wUsrRid.GetValueOrDefault());
                // UcEnterStaffVM.GetStaffInfo();



                UcDateVM.wDate = listdata.wRecordDatetime;
                UcDateVM.wTime = listdata.wRecordDatetime;

            }

            base.Preload();
        }

        public void InitControl() {

            foreach (var item in AuthCB.ItemList) {
                item.IsSelected = false;
            }
            TouchTypeOptLst = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "TOUCH_TYPE").OrderBy(q => q.wSeqNo));
            //    TouchTypeOptLst.Insert(0, _EmptyMlookUpItem);
            ServiceCategoryLst = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "Serv_Catgy").OrderBy(q => q.wSeqNo));
            //  ServiceCategoryLst.Insert(0, _EmptyMlookUpItem);
            ServiceSubCategoryLst = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "Serv_SubCatgy" && x.wCode.Substring(0, 2) == ServiceCategoryLst.FirstOrDefault().wCode).OrderBy(q => q.wCode));
            //   ServiceSubCategoryLst.Insert(0, _EmptyMlookUpItem);
        }



        private void __ucAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                if (!string.IsNullOrEmpty(_UcAgentVM.wAgentCodeIn)) {

                    VIPServiceData.wAgentCodeIn = _UcAgentVM.wAgentCodeIn;
                }
            }

        }

        private void __VIPServiceData_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wServiceCategory") {
                ServiceSubCategoryLst = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "Serv_SubCatgy" && x.wCode.Substring(0, 2) == VIPServiceData.wServiceCategory).OrderBy(q => q.wCode));
                //if (ServiceSubCategoryLst.Count != 0) {
                //    VIPServiceData.wServiceSubCategory = ServiceSubCategoryLst.FirstOrDefault().wCode;
                //}
                VIPServiceData.wServiceSubCategory = "";
            }

        }


        private async void LoadStaffData() {

            try {
                //IsBusy = true;

                GetVIPServiceStaffRt _rt = new GetVIPServiceStaffRt() {
                    pTableRID = VIPServiceData.RowID,
                    pTableName = "eVIPService"

                };


                GetVIPServiceStaffRp _rp = await __repository.GetVIPServiceStaffAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {

                        GetVIPServiceStaffLst = new DataList<GetVIPServiceStaffResult>(_rp.wLst);

                    } else {
                        GetVIPServiceStaffLst = new DataList<GetVIPServiceStaffResult>();
                    }

                }

                GetVIPInTouchAgentIdentityRp _rpId = await __repository.GetVIPInTouchAgentIdentityAsync(new GetVIPInTouchAgentIdentityRt {
                    pRowID = 0,
                    pTableRID = VIPServiceData.RowID,
                    pTableName = "eVIPService"
                });

                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {

                        foreach (var item in AuthCB.ItemList) {
                            item.IsSelected = false;
                            if (_rpId.wLst.Any(x => x.wAuthIdentity == item.Key)) {
                                item.IsSelected = true;
                            }
                        }

                    }

                    if (AuthCB.ItemList.Where(x => x.IsSelected == true).Any()) {

                        AuthCB.SelectItemStr = SetAuthCBStr();

                    }

                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private string SetAuthCBStr() {
            string str = string.Empty;
            foreach (var item in AuthCB.ItemList.OrderBy(o => o.Key)) {
                if (item.IsSelected) {
                    str = string.IsNullOrEmpty(str) ? ("" + item.Title) : ((str + "\n") + item.Title);
                }

            }
            return str;
        }




        private void RemoveUserCommandAction(GetVIPServiceStaffResult pRecord) {
            try {
                GetVIPServiceStaffLst.Remove(pRecord);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void AddUsrCommandAction() {
            if (UcStaffVM.UsrData != null && !GetVIPServiceStaffLst.Where(x => x.wUsrRID == UcStaffVM.UsrData.RowID).Any()) {
                GetVIPServiceStaffLst.Add(new GetVIPServiceStaffResult() {
                    RowID = 0,
                    wUsrRID = UcStaffVM.UsrData.RowID,
                    wUsrId = UcStaffVM.UsrData.wUsrId,
                    wTableRid = VIPServiceData.RowID,
                    wCName = UcStaffVM.UsrData.wUsrCName,
                    wTableName = "eVIPService",
                    //   wTitle = UcStaffVM.UsrData.wTitle

                });
            }
        }

        private void OnCancel() {

            PopupClose(false);
        }

        private void OnConfirm() {

            if (ValidationCheck()) {
                Check_ActionCodeProcess("UPDATE", new ModelBase() {
                    bActionType = ActionType.UPDATE
                }, ViewModelCode.VIPSERVICEPOP);
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            SaveData();

        }

        private async void SaveData() {
            //   IsBusy = true;
            try {
                string _AuditLog = "";

                VIPServiceData.wUpdBy = UpdateUserRid ?? 0;
                VIPServiceData.wRecordDatetime = UcDateVM.wDateTime.GetValueOrDefault();
                VIPServiceData.wUsrRid = LoginInfo.wUserRid.GetValueOrDefault();

                List<GetVIPServiceResult> serviceData = new List<GetVIPServiceResult>();
                serviceData.Add(VIPServiceData);

                List<GetVIPServiceDtlResult> serviceDtlData = new List<GetVIPServiceDtlResult>();

                serviceDtlData.Add(new GetVIPServiceDtlResult {
                    RowID = _DtlRowID,
                    wVIPServiceRid = VIPServiceData.RowID,
                    wStatus = VIPServiceData.wStatus,
                    wRemark = string.IsNullOrEmpty(VIPServiceData.wRemark) ? "" : VIPServiceData.wRemark,
                    wAuditLog = _AuditLog,
                    //wUpdBy = UpdateUserRid
                    wUpdBy = UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now
                });

                List<GetVIPInTouchAgentIdentityResult> agentData = new List<GetVIPInTouchAgentIdentityResult>();
                foreach (var item in AuthCB.ItemList.Where(x => x.IsSelected == true)) {
                    agentData.Add(new GetVIPInTouchAgentIdentityResult {
                        RowID = 0,
                        wTableRid = VIPServiceData.RowID,
                        wTableName = "eVIPService",
                        wAuthIdentity = item.Key
                    });
                }


                SUNVIP_SetVIPServiceRecordRt _rt = new SUNVIP_SetVIPServiceRecordRt {
                    GetVIPServiceData = serviceData.ToArray(),
                    GetVIPServiceDtlData = serviceDtlData.ToArray(),
                    AgentIdentityData = agentData.ToArray(),
                    StaffData = GetVIPServiceStaffLst.ToArray(),
                    InsertUpdate_Mode = ParamIn.bActionType == ActionType.INSERT ? 'I' : 'U',
                    CompNo = LoginInfo.wCompNo

                };

                SUNVIP_SetVIPServiceRecordRp _rp = await __repository.SUNVIP_SetVIPServiceRecordAsync(_rt);

                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand(PopupResultType.Success);
                } else {

                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);


                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            //finally {
            //    IsBusy = false;
            //}
        }

        private bool ValidationCheck() {
            //validation

            if (string.IsNullOrEmpty(VIPServiceData.wInTouchType)) {
                ShowMessage(DialogType.Error, Lang.txtInputErr_Intouchtype);
                return false;
            }

            if (string.IsNullOrEmpty(VIPServiceData.wServiceCategory)) {
                ShowMessage(DialogType.Error, Lang.txtInputErr_ServiceType1);
                return false;
            }

            if (string.IsNullOrEmpty(VIPServiceData.wServiceSubCategory)) {
                ShowMessage(DialogType.Error, Lang.txtInputErr_ServiceType2);
                return false;
            }

            if (string.IsNullOrEmpty(VIPServiceData.wStatus.ToString().Replace(" ", string.Empty))) {
                ShowMessage(DialogType.Error, Lang.txtInTouchInputErr_Status);
                return false;
            }

            if (VIPServiceData.wCompNo == 0) {
                ShowMessage(DialogType.Error, Lang.txtInputErr_Location);
                return false;
            }

            //if (VIPServiceData.wIsCrossborder == '\0') {
            //    ShowMessage(DialogType.Error, Lang.txtInputErr_CrossBorder);
            //    return false;
            //}


            if (string.IsNullOrEmpty(VIPServiceData.wIsCrossborder.ToString().Replace(" ", string.Empty))) {
                ShowMessage(DialogType.Error, Lang.txtInputErr_CrossBorder);
                return false;
            }

            if (string.IsNullOrEmpty(VIPServiceData.wInTouchType)) {
                ShowMessage(DialogType.Error, Lang.txtTouchType);
                return false;
            }

            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Error, Lang.txtInTouchInputErr_Agent);
                return false;
            }

            if (GetVIPServiceStaffLst.Count() == 0) {
                ShowMessage(DialogType.Error, Lang.txtInputErr_staff);
                return false;
            }

            //if (VIPServiceData.wStatus == '\0') {
            //    ShowMessage(DialogType.Error, Lang.txtInTouchInputErr_Status);
            //    return false;
            //}

            if (UcDateVM.wDateTime == null) {
                ShowMessage(DialogType.Error, Lang.txtInputErr_DateTime);
                return false;
            }

            if (string.IsNullOrEmpty(AuthCB.SelectItemStr)) {
                ShowMessage(DialogType.Error, Lang.txtInputErr_Identity);
                return false;
            }

            if (GetVIPServiceStaffLst.Count == 0) {
                ShowMessage(DialogType.Error, Lang.txtInTouchInputErr_UserLst);
                return false;
            }

            return true;
        }



    }
}
