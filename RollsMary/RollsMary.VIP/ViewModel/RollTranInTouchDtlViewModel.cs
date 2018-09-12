using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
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

namespace RollsMary.VIP.ViewModel {
    public class RollTranInTouchDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RollTranInTouchDtlViewModel>(TypeKey);
            //  GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        public RollTranInTouchDtlViewModel(IVIPRepository pRepository) {
            __repository = pRepository;
        }

        public override bool Before_SaveCommand() {
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            if (EditMode) {
                Save_Data();
            } else {
                GetVIPRollTranResult selectedRollTranID = new GetVIPRollTranResult();
                if (DataSet_RollTran.Where(a => a.wRollTranChecked == true).Count() != 1) {
                    ShowMessage(DialogType.Error, Lang.txtMsgOnlyOneRollingRecordIsAllowed);
                    return;
                } else {
                    //selectedRollTranID = DataSet_RollTran.Where(a => a.wRollTranChecked == true).Select(a => a.wTranNo).FirstOrDefault();
                    selectedRollTranID = DataSet_RollTran.Where(a => a.wRollTranChecked == true).FirstOrDefault();
                }
                Save_Data(selectedRollTranID);
            }
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            //     Del_Data();
            base.Run_DelCommand();
        }

        #region "private properties"
        private IVIPRepository __repository;


        private string _sort = "_Desc";
        public string Sort { get { return _sort; } set { Set(() => Sort, ref _sort, value); } }

        #endregion "private properties"


        #region Dataset

        private ObservableCollection<GetVIPRollTranResult> _DataSet_RollTran_Full;
        public ObservableCollection<GetVIPRollTranResult> DataSet_RollTran_Full {
            get {
                if (_DataSet_RollTran_Full == null) _DataSet_RollTran_Full = new ObservableCollection<GetVIPRollTranResult>();
                return _DataSet_RollTran_Full;
            }
            set {
                if (_DataSet_RollTran_Full == null) _DataSet_RollTran_Full = new ObservableCollection<GetVIPRollTranResult>();
                Set(() => DataSet_RollTran_Full, ref _DataSet_RollTran_Full, value);
                RaisePropertyChanged("DataSet_RollTran_Full");
            }
        }

        private ObservableCollection<GetVIPRollTranResult> _DataSet_RollTran;
        public ObservableCollection<GetVIPRollTranResult> DataSet_RollTran {
            get {
                if (_DataSet_RollTran == null) _DataSet_RollTran = new ObservableCollection<GetVIPRollTranResult>();
                return _DataSet_RollTran;
            }
            set {
                if (_DataSet_RollTran == null) _DataSet_RollTran = new ObservableCollection<GetVIPRollTranResult>();
                Set(() => DataSet_RollTran, ref _DataSet_RollTran, value);
                RaisePropertyChanged("DataSet_RollTran");
            }
        }


        private GetVIPRollTranInTouchResult _DataSet_RollTranInTouch;
        public GetVIPRollTranInTouchResult DataSet_RollTranInTouch {
            get {
                if (_DataSet_RollTranInTouch == null) _DataSet_RollTranInTouch = new GetVIPRollTranInTouchResult();
                return _DataSet_RollTranInTouch;
            }
            set {
                if (_DataSet_RollTranInTouch == null) _DataSet_RollTranInTouch = new GetVIPRollTranInTouchResult();
                Set(() => DataSet_RollTranInTouch, ref _DataSet_RollTranInTouch, value);
                RaisePropertyChanged("DataSet_RollTranInTouch");
            }
        }


        private List<GetVIPInTouchAgentIdentityResult> _DataSet_InTouchAgentIdentity;
        public List<GetVIPInTouchAgentIdentityResult> DataSet_InTouchAgentIdentity {
            get {
                if (_DataSet_InTouchAgentIdentity == null) _DataSet_InTouchAgentIdentity = new List<GetVIPInTouchAgentIdentityResult>();
                return _DataSet_InTouchAgentIdentity;
            }
            set {
                if (_DataSet_InTouchAgentIdentity == null) _DataSet_InTouchAgentIdentity = new List<GetVIPInTouchAgentIdentityResult>();
                Set(() => DataSet_InTouchAgentIdentity, ref _DataSet_InTouchAgentIdentity, value);
                RaisePropertyChanged("DataSet_InTouchAgentIdentity");
            }
        }

        private List<GetVIPServiceStaffResult> _DataSet_Staff;
        public List<GetVIPServiceStaffResult> DataSet_Staff {
            get {
                if (_DataSet_Staff == null) _DataSet_Staff = new List<GetVIPServiceStaffResult>();
                return _DataSet_Staff;
            }
            set {
                if (_DataSet_Staff == null) _DataSet_Staff = new List<GetVIPServiceStaffResult>();
                Set(() => DataSet_Staff, ref _DataSet_Staff, value);
                RaisePropertyChanged("DataSet_Staff");
            }
        }

        private ObservableCollection<GetUser_UserControlResult> _DataSet_UserLst;
        public ObservableCollection<GetUser_UserControlResult> DataSet_UserLst {
            get {
                if (_DataSet_UserLst == null) _DataSet_UserLst = new ObservableCollection<GetUser_UserControlResult>();
                return _DataSet_UserLst;
            }
            set {
                if (_DataSet_UserLst == null) _DataSet_UserLst = new ObservableCollection<GetUser_UserControlResult>();
                Set(() => DataSet_UserLst, ref _DataSet_UserLst, value);
                RaisePropertyChanged("DataSet_UserLst");
            }
        }

        private RelayCommand<object> __SetSortingCommand;

        public RelayCommand<object> SetSortingCommand {
            get {
                if (__SetSortingCommand == null) {
                    __SetSortingCommand = new RelayCommand<object>((param) => OnSetSortingCommand(param));
                }
                return __SetSortingCommand;
            }
        }

        #endregion

        //private ObservableCollection<GetAgentByAgentCode_UserControlResult> _DataSet_TipsTranAgentLst;
        //public ObservableCollection<GetAgentByAgentCode_UserControlResult> DataSet_TipsTranAgentLst {
        //    get {
        //        if (_DataSet_TipsTranAgentLst == null) _DataSet_TipsTranAgentLst = new ObservableCollection<GetAgentByAgentCode_UserControlResult>();
        //        return _DataSet_TipsTranAgentLst;
        //    }
        //    set {
        //        if (_DataSet_TipsTranAgentLst == null) _DataSet_TipsTranAgentLst = new ObservableCollection<GetAgentByAgentCode_UserControlResult>();
        //        Set(() => DataSet_TipsTranAgentLst, ref _DataSet_TipsTranAgentLst, value);
        //        RaisePropertyChanged("DataSet_TipsTranAgentLst");
        //    }
        //}

        private int _RollTranChecked = 0;

        private bool _SearchButtonIsEnabled = false;
        public bool SearchButtonIsEnabled {
            get { return _SearchButtonIsEnabled; }
            set {
                Set(() => SearchButtonIsEnabled, ref _SearchButtonIsEnabled, value);
                RaisePropertyChanged("SearchButtonIsEnabled");
            }
        }


        private bool _EditMode = false;
        public bool EditMode {
            get { return _EditMode; }
            set {
                Set(() => EditMode, ref _EditMode, value);
                SearchVisibility = EditMode ? Visibility.Collapsed : Visibility.Visible;
                InTouchType = EditMode ? Lang.txtEditInTouchType : Lang.txtCreateInTouchType;
                RaisePropertyChanged("EditMode");
            }
        }

        private Visibility _SearchVisibility = Visibility.Collapsed;
        public Visibility SearchVisibility {
            get { return _SearchVisibility; }
            set {
                Set(() => SearchVisibility, ref _SearchVisibility, value);
                RaisePropertyChanged("SearchVisibility");
            }
        }

        private string _InTouchType = "";
        public string InTouchType {
            get { return _InTouchType; }
            set {
                Set(() => InTouchType, ref _InTouchType, value);
                RaisePropertyChanged("InTouchType");
            }
        }


        private UcAgentViewModel _UcAgentVMSearch;
        public UcAgentViewModel UcAgentVMSearch {
            get {
                if (_UcAgentVMSearch == null) {
                    _UcAgentVMSearch = new UcAgentViewModel();
                    _UcAgentVMSearch.PropertyChanged += UcAgentVMSearch_PropertyChanged;
                    _UcAgentVMSearch.isVisRating = System.Windows.Visibility.Collapsed;
                }
                return _UcAgentVMSearch;
            }
            set {
                Set(() => UcAgentVMSearch, ref _UcAgentVMSearch, value);
            }
        }




        //private UcStaffViewModel _UcStaffVMSearch;
        //public UcStaffViewModel UcStaffVMSearch {
        //    get {
        //        if (_UcStaffVMSearch == null) {
        //            _UcStaffVMSearch = new UcStaffViewModel();
        //        }
        //        return _UcStaffVMSearch;
        //    }
        //    set {
        //        Set(() => UcStaffVMSearch, ref _UcStaffVMSearch, value);
        //    }
        //}

        private UcUserViewModel _UcStaffVMSearch;
        public UcUserViewModel UcStaffVMSearch {
            get {
                if (_UcStaffVMSearch == null) {
                    _UcStaffVMSearch = new UcUserViewModel();
                    _UcStaffVMSearch.wDeptFilter = "HOUSEKEEPER";
                    //_UcStaffVMSearch.UsrDataLst = _UcStaffVMSearch.UsrDataLst.Where(a => a.wDept == "HOUSEKEEPER").ToList();
                    //_UcStaffVMSearch.UsrDataFullLst = _UcStaffVMSearch.UsrDataFullLst.Where(a => a.wDept == "HOUSEKEEPER").ToList();
                }
                return _UcStaffVMSearch;
            }
            set {
                Set(() => UcStaffVMSearch, ref _UcStaffVMSearch, value);
            }
        }


        private UcListV2ViewModel __InTouchAgentIdentity;
        public UcListV2ViewModel InTouchAgentIdentity {
            get {
                if (__InTouchAgentIdentity == null) {
                    __InTouchAgentIdentity = new UcListV2ViewModel() {
                        ItemList = Share.Global.OptionLst.InTouchIdentityOptList.Options,
                        ShowType = UcListShowType.ComboCheckBox,
                        ItemListName = Lang.txtCustomerIdentity,
                        SelectionMode = System.Windows.Controls.SelectionMode.Multiple
                    };

                    // __ServiceChoiceCB.SelectedItem = __ServiceChoiceCB.ItemList[0];
                }
                if (__InTouchAgentIdentity != null) {
                    __InTouchAgentIdentity.PropertyChanged -= __InTouchAgentIdentity_PropertyChanged;
                    __InTouchAgentIdentity.PropertyChanged += __InTouchAgentIdentity_PropertyChanged;
                }

                return __InTouchAgentIdentity;

            }
            set {
                Set(() => InTouchAgentIdentity, ref __InTouchAgentIdentity, value);
            }
        }


        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.UseNewStyle = true;
                    //_UcPagerVM.PageSize = 40;
                    _UcPagerVM.PageSize = 10;
                    _UcPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private UcDateViewModel _UcDateVM;

        public UcDateViewModel UcDateVM {
            get {
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowDate = true;
                    _UcDateVM.IsShowTime = true;
                    //_UcDateVM.wDate = LoginInfo.wPlaceDate;
                    //_UcDateVM.wDateText = Lang.wInDateTime + " : ";
                    _UcDateVM.wDateText = "";
                    _UcDateVM.IsShowDateText = false;
                    _UcDateVM.wDate = DateTime.Now;
                    _UcDateVM.wTime = DateTime.Now;
                    _UcDateVM.DatePickerDisplayDateStart = DateTime.Now;
                }
                return _UcDateVM;
            }
        }

        private UcDateViewModel _UcSearchDateVM;

        public UcDateViewModel UcSearchDateVM {
            get {
                if (_UcSearchDateVM == null) {
                    _UcSearchDateVM = new UcDateViewModel();
                    _UcSearchDateVM.IsShowDate = true;
                    _UcSearchDateVM.IsShowTime = false;
                    //_UcDateVM.wDate = LoginInfo.wPlaceDate;
                    //_UcDateVM.wDateText = Lang.wInDateTime + " : ";
                    _UcSearchDateVM.wDateText = Lang.wDate;
                    _UcSearchDateVM.IsShowDateText = true;
                    _UcSearchDateVM.wDate = null;
                    _UcSearchDateVM.wTime = null;
                }
                return _UcSearchDateVM;
            }
        }


        private void __InTouchAgentIdentity_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedItem":
                    if (sender != null && sender is UcListV2ViewModel) {
                        UcListV2ViewModel _m = (UcListV2ViewModel)sender;
                        __InTouchAgentIdentity.SelectItemStr = __InTouchAgentIdentity.SelectItemStr + "\n" + _m.SelectedItem;

                    }
                    break;
                default:
                    break;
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


        private ICommand _RemoveUsrCommand;
        public ICommand RemoveUsrCommand {
            get {
                if (_RemoveUsrCommand == null) {
                    _RemoveUsrCommand = new RelayCommand<GetUser_UserControlResult>((param) => RemoveUserCommandAction(param));
                }
                return _RemoveUsrCommand;
            }
        }

        private ICommand __SearchRollTranCommand;
        public ICommand SearchRollTranCommand {
            get {
                if (__SearchRollTranCommand == null) {
                    __SearchRollTranCommand = new RelayCommand<object>((param) => SearchRollTranCommandAction());
                }
                return __SearchRollTranCommand;
            }
        }

        private ICommand _CheckedCommand;
        public ICommand CheckedCommand {
            get {
                if (_CheckedCommand == null) {
                    _CheckedCommand = new RelayCommand<object>((param) => OnCheckedCommand(param));
                }
                return _CheckedCommand;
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



        #region "public function"
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ROLLTRANINTOUCHDTL;
            ModuleTitle = Lang.typeVIPSERVICEPOP_Core;
            TitleName = Lang.typeVIPSERVICEPOP_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            InTouchAgentIdentity.Reset();
            _DataSet_RollTran_Full = null;
            _DataSet_RollTran = null;
            _DataSet_RollTranInTouch = null;


            if (ParamIn.bActionType == ActionType.INSERT) {
                //insert data
                EditMode = false;
                DataSet_RollTranInTouch = new GetVIPRollTranInTouchResult();
                DataSet_InTouchAgentIdentity = new List<GetVIPInTouchAgentIdentityResult>();
                DataSet_Staff = new List<GetVIPServiceStaffResult>();
                if (!string.IsNullOrEmpty(ParamIn.bAgentCodeIn)) {
                    GetRollTranInTouchLstResult inputData = ParamIn.bData as GetRollTranInTouchLstResult;
                    SetAgentVMAgentCode(ParamIn.bAgentCodeIn);
                    Load_RollTranData(ParamIn.bAgentCodeIn, inputData.wTranNo);
                    UcAgentVMSearch.wIsEnabled = false;
                    UcSearchDateVM.IsEnable = false;
                    SearchButtonIsEnabled = true;
                }

            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                if (ParamIn.bData is GetRollTranInTouchLst_HistoryResult) {
                    GetRollTranInTouchLst_HistoryResult inputData = ParamIn.bData as GetRollTranInTouchLst_HistoryResult;
                    EditMode = true;
                    Load_Data(inputData.RowID);
                    SetAgentVMAgentCode(ParamIn.bAgentCodeIn);
                    UcAgentVMSearch.wIsEnabled = false;
                    UcSearchDateVM.IsEnable = false;
                    SearchButtonIsEnabled = false;
                }
            }
            //if (wRollTranInTouchRid != 0) {
            //    //update data
            //    EditMode = true;
            //    Load_Data(wRollTranInTouchRid);
            //} else {
            //    //insert data
            //    EditMode = false;
            //    DataSet_RollTranInTouch = new GetVIPRollTranInTouchResult();
            //    DataSet_InTouchAgentIdentity = new List<GetVIPInTouchAgentIdentityResult>();
            //    DataSet_Staff = new List<GetVIPServiceStaffResult>();
            //}

            //base.Preload();
        }

        public override void Run_SearchCommand() {
            //LoadData(true);
            base.Run_SearchCommand();
        }
        #endregion

        private async void Load_RollTranData(string pAgentCodeIn, string wRollTranNo = "") {
            try {
                IsBusy = true;
                GetVIPRollTranRt _rt = null;
                _rt = new GetVIPRollTranRt() {
                    pAgendCodeIn = pAgentCodeIn,
                    pInDateTime = UcSearchDateVM.wDate,
                    pPageNum = 1,
                    pPageSize = 99999999
                };

                GetVIPRollTranRp _rp = await __repository.GetVIPRollTranAsync(_rt);

                if (_rp.msg == "OK") {

                    foreach (GetVIPRollTranResult data in _rp.wLst) {
                        if (data.wTranNo == wRollTranNo) {
                            data.wRollTranChecked = true;
                            _UcDateVM.DatePickerDisplayDateStart = data.wInDateTime.GetValueOrDefault();
                            RaisePropertyChanged("UcDateVM");
                            _RollTranChecked += 1;
                        }
                    }

                    DataSet_RollTran = DataSet_RollTran_Full = new ObservableCollection<GetVIPRollTranResult>(_rp.wLst);
                    if (ParamIn.bActionType == ActionType.INSERT && string.IsNullOrEmpty(wRollTranNo) && DataSet_RollTran.Count > 0) {
                        DataSet_RollTran[0].wRollTranChecked = true;
                        _UcDateVM.DatePickerDisplayDateStart = DataSet_RollTran[0].wInDateTime.GetValueOrDefault();
                    }

                    UcPagerVM.RecordCount = _rp.wRecordCount.GetValueOrDefault();
                    DataSetFilter(DataSet_RollTran_Full);

                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void Load_Data(long wRollTranInTouchRollId) {
            try {
                IsBusy = true;
                GetVIPRollTranInTouchRt _rt = new GetVIPRollTranInTouchRt() {
                    pRowID = wRollTranInTouchRollId
                };

                GetVIPRollTranInTouchRp _rp = await __repository.GetVIPRollTranInTouchAsync(_rt);

                if (_rp.msg == "OK") {
                    if (_rp.wRollTranInTouch != null) {
                        DataSet_RollTranInTouch = _rp.wRollTranInTouch;
                        DataSet_InTouchAgentIdentity = _rp.wAgentIdentityLst.ToList();
                        DataSet_Staff = _rp.wStaffLst.ToList();
                        UcDateVM.wDate = DataSet_RollTranInTouch.wCurDateTime;
                        UcDateVM.wTime = DataSet_RollTranInTouch.wCurDateTime;
                        SetFormData();
                    }
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }





        #region "private function"
        private void Save_Data(GetVIPRollTranResult RollTranInTouchID = null) {
            try {

                IsBusy = true;
                char InsertUpdate_Mode = ' ';

                //validation
                //if (DataSet_RollTranInTouch.wStatus == '\0' || string.IsNullOrEmpty(InTouchAgentIdentity.SelectItemStr) ||
                //    DataSet_UserLst.Count == 0 || UcDateVM.wDateTime == null) {
                //    ShowMessage(DialogType.Error, Lang.global_msgInfoInputMissing);
                //    return;
                //}

                if (DataSet_RollTranInTouch.wStatus == '\0') {
                    ShowMessage(DialogType.Error, Lang.txtInTouchInputErr_Status);
                    return;
                } else if (string.IsNullOrEmpty(InTouchAgentIdentity.SelectItemStr)) {
                    ShowMessage(DialogType.Error, Lang.txtInTouchInputErr_AgentIdentity);
                    return;
                } else if (DataSet_UserLst.Count == 0) {
                    ShowMessage(DialogType.Error, Lang.txtInTouchInputErr_UserLst);
                    return;
                } else if (UcDateVM.wDateTime == null) {
                    ShowMessage(DialogType.Error, Lang.txtInTouchInputErr_Date);
                    return;
                }



                if (EditMode) {
                    DataSet_RollTranInTouch.wIsAPI = 'N';
                    DataSet_RollTranInTouch.wCompNo = LoginInfo.wCompNo;
                    DataSet_RollTranInTouch.wLatitude = 0;
                    DataSet_RollTranInTouch.wLongitude = 0;
                    DataSet_RollTranInTouch.wPublicIP = "";
                    DataSet_RollTranInTouch.wCurDateTime = UcDateVM.wDateTime.GetValueOrDefault();
                    DataSet_RollTranInTouch.wUpdBy = UpdateUserRid ?? 0;
                    DataSet_RollTranInTouch.wUpdDt = DateTime.Now;
                    DataSet_RollTranInTouch.wRemark = string.IsNullOrEmpty(DataSet_RollTranInTouch.wRemark) ? "" : DataSet_RollTranInTouch.wRemark;
                    InsertUpdate_Mode = 'U';
                } else if (RollTranInTouchID != null) {
                    if (RollTranInTouchID.wInDateTime > UcDateVM.wDateTime) {
                        ShowMessage(DialogType.Error, Lang.txtInTouchDateTimeEnterDateTime);
                        return;
                    }
                    DataSet_RollTranInTouch.wRollTranNo = RollTranInTouchID.wTranNo;
                    DataSet_RollTranInTouch.wIsAPI = 'N';
                    DataSet_RollTranInTouch.wCompNo = LoginInfo.wCompNo;
                    DataSet_RollTranInTouch.wLatitude = 0;
                    DataSet_RollTranInTouch.wLongitude = 0;
                    DataSet_RollTranInTouch.wPublicIP = "";
                    DataSet_RollTranInTouch.wCurDateTime = UcDateVM.wDateTime.GetValueOrDefault();
                    DataSet_RollTranInTouch.wUpdBy = UpdateUserRid ?? 0;
                    DataSet_RollTranInTouch.wUpdDt = DateTime.Now;
                    DataSet_RollTranInTouch.wRemark = string.IsNullOrEmpty(DataSet_RollTranInTouch.wRemark) ? "" : DataSet_RollTranInTouch.wRemark;
                    InsertUpdate_Mode = 'I';
                }

                //update staff list
                DataSet_Staff = new List<GetVIPServiceStaffResult>();
                foreach (GetUser_UserControlResult user in DataSet_UserLst) {
                    GetVIPServiceStaffResult data = new GetVIPServiceStaffResult() {
                        RowID = 0,
                        wTableRid = DataSet_RollTranInTouch.RowID,
                        wTableName = "eVIPRollTranInTouch",
                        wUsrRID = user.RowID
                    };
                    DataSet_Staff.Add(data);
                }

                //update agent identity list
                DataSet_InTouchAgentIdentity = new List<GetVIPInTouchAgentIdentityResult>();
                List<string> AgentIdentityLst = InTouchAgentIdentity.SelectItemStr.Split('\n').ToList();
                foreach (string AgentIdentity in AgentIdentityLst) {
                    if (string.IsNullOrEmpty(AgentIdentity)) break;
                    string AgentIdentityKey = InTouchIdentityOptList.Options.Where(a => a.Title == AgentIdentity).Select(a => a.Key).FirstOrDefault();
                    GetVIPInTouchAgentIdentityResult data = new GetVIPInTouchAgentIdentityResult() {
                        RowID = 0,
                        wTableRid = DataSet_RollTranInTouch.RowID,
                        wTableName = "eVIPRollTranInTouch",
                        wAuthIdentity = AgentIdentityKey
                    };
                    DataSet_InTouchAgentIdentity.Add(data);
                }


                List<GetVIPRollTranInTouchResult> InTouch = new List<GetVIPRollTranInTouchResult>();
                InTouch.Add(DataSet_RollTranInTouch);

                SetVIPRollTranInTouchRt _rt = new SetVIPRollTranInTouchRt() {
                    RollTranInTouchData = InTouch.ToArray(),
                    StaffData = DataSet_Staff.ToArray(),
                    AgentIdentityData = DataSet_InTouchAgentIdentity.ToArray(),

                    InsertUpdate_Mode = InsertUpdate_Mode,
                    CompNo = LoginInfo.wCompNo
                };

                SetVIPRollTranInTouchRp _rp = __repository.SetVIPRollTranInTouch(_rt);

                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void AddUsrCommandAction() {
            GetUser_UserControlResult selectedUsrRowID = UcStaffVMSearch.UsrData;
            if (selectedUsrRowID != null) {
                if (DataSet_UserLst.Where(a => a.RowID == selectedUsrRowID.RowID).Count() == 0)
                    DataSet_UserLst.Add(selectedUsrRowID);
            }
        }

        private void RemoveUserCommandAction(GetUser_UserControlResult pRecord) {
            try {
                DataSet_UserLst.Remove(pRecord);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private async void SetFormData() {

            //set agent identity list
            foreach (GetVIPInTouchAgentIdentityResult agent in DataSet_InTouchAgentIdentity) {
                string AuthIdentityDisplay = Share.Global.OptionLst.InTouchIdentityOptList.Options.Where(a => a.Key == agent.wAuthIdentity).Select(a => a.Title).FirstOrDefault();
                InTouchAgentIdentity.SelectItemStr += AuthIdentityDisplay + "\n";
            }
            //set staff follow list
            foreach (GetVIPServiceStaffResult staff in DataSet_Staff) {
                GetUsr_ByRowIDRt _rt = new GetUsr_ByRowIDRt() {
                    pRowID = staff.wUsrRID
                };

                GetUsr_ByRowIDRp _rp = await __repository.GetUsr_ByRowIDAsync(_rt);
                GetUsr_ByRowIDResult return_usr_data = _rp.wLst.FirstOrDefault();
                GetUser_UserControlResult usrData = new GetUser_UserControlResult() {
                    RowID = return_usr_data.RowID,
                    // wCName = return_usr_data.wCName,
                    //  wName = return_usr_data.wName
                    wUsrCName = return_usr_data.wCName,
                    wUsrId = return_usr_data.wUsrId
                };

                DataSet_UserLst.Add(usrData);
            }
        }

        private void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SortParam")
                Sort = _UcPagerVM.SortParam;

            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    DataSetFilter(DataSet_RollTran_Full, true);
                    break;
            }
        }

        private void DataSetFilter(ObservableCollection<GetVIPRollTranResult> pDataSet_RollTran_FULL, bool pIsReload = false) {
            if (pDataSet_RollTran_FULL != null) {

                var sortkey = typeof(GetVIPRollTranResult).GetProperty(Sort.Replace("_Desc", ""));

                if (sortkey == null) {
                    sortkey = typeof(GetVIPRollTranResult).GetProperty("wInDateTime");
                }

                if (Sort.Contains("_Desc")) {
                    DataSet_RollTran = new ObservableCollection<GetVIPRollTranResult>(pDataSet_RollTran_FULL.OrderByDescending(o => sortkey.GetValue(o, null)).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
                } else {
                    DataSet_RollTran = new ObservableCollection<GetVIPRollTranResult>(pDataSet_RollTran_FULL.OrderBy(o => sortkey.GetValue(o, null)).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
                }

                // SelectedDataSetAgent = DataSet_TipsTran.FirstOrDefault();
            }
        }

        private void SearchRollTranCommandAction() {
            GetAgentByAgentCode_UserControlResult data = UcAgentVMSearch.AgentData;
            if (data != null) {
                Load_RollTranData(data.wAgentCodeIn);
            }
        }

        private void OnSetSortingCommand(object pData) {

            if (pData.ToString() == this.Sort.Replace("_Desc", "")) {
                if (this.Sort.Contains("_Desc"))
                    this.Sort = pData.ToString();
                else
                    this.Sort = pData.ToString() + "_Desc";

            } else {
                this.Sort = pData.ToString();
            }

            DataSetFilter(DataSet_RollTran_Full, true);
        }

        private void OnCheckedCommand(object obj) {
            var _list = (GetVIPRollTranResult)obj;



            _list.wRollTranChecked = !_list.wRollTranChecked;

            if (_list.wRollTranChecked) {

                foreach (GetVIPRollTranResult data in DataSet_RollTran) {
                    data.wRollTranChecked = false;
                }

                _UcDateVM.DatePickerDisplayDateStart = _list.wInDateTime.GetValueOrDefault();
                _list.wRollTranChecked = true;
            }


            //if (_list.wRollTranChecked == false) {
            //    _RollTranChecked -= 1;
            //} else {
            //    _RollTranChecked += 1;
            //}

            //if (_RollTranChecked > 1) {
            //    ShowMessage(DialogType.Information, Lang.txtInputErr_OnlyOneRecordAllowed);
            //    _list.wRollTranChecked = false;
            //    _RollTranChecked -= 1;
            //    return;
            //}





        }

        private void UcAgentVMSearch_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {

                case "wAgentCodeIn":
                    //if (UcAgentVMSearch.UsrData != null) {
                    //    string searchstring = UcStaffVM.UsrData.wCName;
                    //    Load_UserList(UcDepartmentVM.SelectedDepartment.KeyID.GetValueOrDefault(), UcDepartmentVM.SelectedTeam.RowID, searchstring);
                    //} else
                    //    Load_UserList(UcDepartmentVM.SelectedDepartment.KeyID.GetValueOrDefault(), UcDepartmentVM.SelectedTeam.RowID, "");
                    GetAgentByAgentCode_UserControlResult data = UcAgentVMSearch.AgentData;
                    if (data != null) {
                        Load_RollTranData(data.wAgentCodeIn);
                    }
                    break;
            }
        }


        private void SetAgentVMAgentCode(string pAgentCodeIn) {
            if (string.IsNullOrEmpty(UcAgentVMSearch.wAgentCodeIn)) {
                UcAgentVMSearch.wAgentCodeIn = pAgentCodeIn;
                RaisePropertyChanged("UcAgentVM");
            }

        }


        private void OnCancel() {
            PopupClose(false);
        }

        private void OnConfirm() {

            if (EditMode) {
                Check_ActionCodeProcess("UPDATE", new ModelBase() {
                    bActionType = ActionType.UPDATE
                }, ViewModelCode.ROLLTRANINTOUCHDTL);
            } else {
                Check_ActionCodeProcess("INSERT", new ModelBase() {
                    bActionType = ActionType.INSERT
                }, ViewModelCode.ROLLTRANINTOUCHDTL);
            }



        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (EditMode) {
                Save_Data();
            } else {
                GetVIPRollTranResult selectedRollTranID = new GetVIPRollTranResult();
                if (DataSet_RollTran.Where(a => a.wRollTranChecked == true).Count() != 1) {
                    ShowMessage(DialogType.Error, Lang.txtMsgOnlyOneRollingRecordIsAllowed);
                    return;
                } else {
                    selectedRollTranID = DataSet_RollTran.Where(a => a.wRollTranChecked == true).FirstOrDefault();
                    Save_Data(selectedRollTranID);
                }

            }

        }



        #endregion
    }
}
