using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Rolling.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Helpers.CardReader;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Threading;

namespace RollsMary.Rolling.ViewModel {
    public class CounterRollingViewModel : ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            //if (_UcPagerVM != null) {
            //    _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
            //    _UcPagerVM.Cleanup();
            //}

            //if (UcAgentVM != null) {
            //    UcAgentVM.PropertyChanged -= UcAgentVM_PropertyChanged;
            //    UcAgentVM.Cleanup();
            //}

            //Messenger.Default.Unregister<UpdateCountMessage>(this, OnUpdateCountMessage);
            //Messenger.Default.Unregister<CounterCardReadMessage>(this, TypeKey, OnCounterCardReadMessage);

            if (UcNationVM != null) {
                //UcNationVM.EnteredCountry.PropertyChanged -= UcNationVMCountry_PropertyChanged;
                UcNationVM.Cleanup();
            }

            if (_UcPagerVM_RC != null) {
                _UcPagerVM_RC.PropertyChanged -= _UcPagerVM_RC_PropertyChanged;
                _UcPagerVM_RC.Cleanup();
            }

            base.Cleanup();
        }


        private RollingRepository __repository = new RollingRepository();
        private long? __UpdateAuthRid;
        private bool __skipCheckAddCapital = false;
        private GetCounterRollingRollTranResult __pRecord = null;
        private bool __isSaveRolling = false;
        private string __GuidType = "CRL"; // CRL | BRL | TRL |TBR
        private string __Guid = "";
        private bool __ConfirmSave = false;
        private string __pTranNo = string.Empty;
        private bool __isSavePrintSlip = false;
        private bool __continueSave = true;
        private SMSFirstRollFollowModel _firstRoll = null;

        private string _ProvinceCode_Org = "";
        private string _CountyCode_Org = "";
        private string _CityCode_Org = "";

        private long? _CageUpdateBy = 0;
        private long? _PlaceUpdateBy = 0;


        public CounterRollingViewModel(IRollingRepository pRepository) {
            //_repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
        }



        public override void Set_ViewModel() {

            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COUNTERROLLING;
            //@@ModuleTitle = Lang.typeCOUNTERROLLING_Core;

            base.TitleName = Lang.typeCOUNTERROLLING_Core;
            ReadCardCommand = new RelayCommand(OnReadCardCommand);
            // WriteTempCardCommand = new RelayCommand(OnWriteTempCardCommand);
            //AmountEnterSaveCommand = new RelayCommand(OnAmountEnterSave);

            base.Set_ViewModel();
        }

        public override void Preload() {
            RegisterMessage();

            //------------------------Reset Default Value--------------------------------------

            string _allowQRScan = SysInfo.mSysTable.Where(x => x.wItemCode == "ALLOW_QR_SCAN" && x.wType == "SYS" && x.wCompNo == LoginInfo.wCompMainNo).Select(s => s.wValue).FirstOrDefault() ?? "";
            if (string.IsNullOrEmpty(_allowQRScan)) {
                _allowQRScan = SysInfo.mSysTable.Where(x => x.wItemCode == "ALLOW_QR_SCAN" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            }
            PrintQRCode = _allowQRScan == "Y";

            string _enableNationVM = SysInfo.mSysTable.Where(x => x.wItemCode == "Rolling_NationVM_On_Off" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "N";
            IsSysEnableNationVM = _enableNationVM == "Y" ? true : false;
            IsEnableNationVM = IsSysEnableNationVM;
            IsNationVMVisibility = IsSysEnableNationVM ? Visibility.Visible : Visibility.Collapsed;

            string _enableSettleCurrCode = SysInfo.mSysTable.Where(x => x.wItemCode == "IS_NOT_ENABLE_RATE_TYPE_LOCATION" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "N";
            string[] _enableSettleCurrCodeList = string.IsNullOrEmpty(_enableSettleCurrCode) ? new string[] { } : _enableSettleCurrCode.Split(',');
            IsEnableSettleCurrCode = !_enableSettleCurrCodeList.Any(x => x == LoginInfo.wLocation.ToString());
            VisSettleCurrCode = IsEnableSettleCurrCode ? Visibility.Visible : Visibility.Collapsed;
            HideColumns = IsEnableSettleCurrCode ? "" : "7";

            if (IsEnableRollService == "Y") VisNewRollSer = Visibility.Visible;
            //int __curCompNo;

            if (!(ParamIn is Model.RollingModel)) {
                IsFlow = false;
            }
            __skipCheckAddCapital = false;
            __pTranNo = string.Empty;
            __isSaveRolling = false;
            __GuidType = "CRL";
            __Guid = "";
            __ConfirmSave = false;
            __pRecord = null;


            wBPlayRefNo = "";
            wTelbSessionID = null;
            wTelebetRid = 0;
            wCustomerRID = 0;
            wTelbType = "";
            wTelbCustomerID = "";
            wExtNo = "";
            wCreditType = "";

            UcAgentVM.wIsEnabled = true;
            ResetAgent();
            ResetDetail();

            //__curCompNo = LoginInfo.wCompNo;
            UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            UcDateShiftVM.wShift = LoginInfo.wInputShift;
            UcDateShiftVM.wDate = LoginInfo.wInputDate;


            _UcCompanyCurrVM = null;


            IsEnableAmount = true;
            DockPanelDock = "Right";

            if (ParamIn != null) {
                if (ParamIn.bFunctionCd == ViewModelCode.TELEBETROLLINGREQUESTLST) {
                    IsFlow = true;
                    IsEnableAmount = false;
                    DockPanelDock = "Left";
                }
            }

            Set_CommandEnable();



            //----------------------------------------------------------------------------------

            isAllSelectRollModeComp = SysInfo.IsAllSelectRollModeComp();

            isEnableChipCode = false;
            UcCompanyCurrVM.IsCurrCodeEnabled = false;

            VisPlayType = isAllSelectRollModeComp ? Visibility.Visible : Visibility.Collapsed;

            switch (LoginInfo.wCompNo) {
                //switch (__curCompNo) {
                case 35:
                case 42:
                    VisCustType = Visibility.Visible;
                    break;
                default:
                    VisCustType = Visibility.Collapsed;
                    break;
            }

            wPlayType = isAllSelectRollModeComp ? "LIVE" : string.Empty;

            RaisePropertyChanged("VisCounterDtl");

            TabItemForATATitle = string.Format(Lang.txtRollingCenterHasNoRollTran, 0);

            Run_Base_Command(CommandLst.SearchCommand);


            base.Preload();
        }


        private void RegisterMessage() {
            Messenger.Default.Unregister<ShiftCutMessage>(this, OnShiftCutMessage);
            Messenger.Default.Unregister<UpdateCountMessage>(this, OnUpdateCountMessage);
            Messenger.Default.Unregister<CounterCardReadMessage>(this, TypeKey, OnCounterCardReadMessage);

            Messenger.Default.Register<ShiftCutMessage>(this, OnShiftCutMessage);
            Messenger.Default.Register<UpdateCountMessage>(this, OnUpdateCountMessage);
            Messenger.Default.Register<CounterCardReadMessage>(this, TypeKey, OnCounterCardReadMessage);

            Console.WriteLine(string.Concat("Reg===================================================================================================================", TypeKey));
        }
        private void OnShiftCutMessage(ShiftCutMessage pMessage) {
            UcDateShiftVM.wDate = pMessage.CurrentCompDate;
            UcDateShiftVM.wShift = (pMessage.CurrentCompShift ?? ' ').ToString();
        }

        private void OnUpdateCountMessage(UpdateCountMessage pMsg) {
            if (pMsg.Type == SignalRCode.CounterRolling && !__isSaveRolling) {
                LoadData();
            } else
            if (pMsg.Type == SignalRCode.RollingCentre && !__isSaveRolling) {
                LoadRollingCenter();
            }
        }

        private void OnCounterCardReadMessage(CounterCardReadMessage pMsg) {
            Console.WriteLine("Check=======================================================================================================================");
            string IsPopMsgAgentChange = SysInfo.GetLoginInfoSysParam("IS_POP_AGENT_CHANGE", "");
            bool IsAgentChange = false;
            if (!string.IsNullOrEmpty(pMsg.wAgentCode) && !__isSaveRolling) {
                if (IsPopMsgAgentChange == "Y" && !string.IsNullOrEmpty(UcAgentVM.wAgentCode) &&
                    (UcAgentVM.AgentData.wAgentCode_Old != pMsg.wAgentCode && UcAgentVM.AgentData.wAgentCode + UcAgentVM.wCardCode != pMsg.wAgentCode)) {
                    if (MessageBox.Show(UcAgentVM.wAgentCode + " > " + pMsg.wAgentCode, Lang.msgReadCardAgentChange, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                        IsAgentChange = true;
                    } else
                        IsAgentChange = false;
                } else {
                    IsAgentChange = true;
                }

                if (IsAgentChange) {
                    LogFatal("\r\n" + LoginInfo.wLoginGuid + "    " + DateTime.UtcNow.AddHours(8) + " OnCounterCardReadMessage" + UcAgentVM.wAgentCode + " > " + pMsg.wAgentCode);
                    //UcAgentVM.wAgentCode = pMsg.wAgentCode;
                    //UcAgentVM.wAgentCodeIn = "";
                    UcAgentVM.OnGetAgentCommand(pMsg.wAgentCode);
                }
            }
        }

        #region Data set
        private ObservableCollection<GetCounterRollingRollTranResult> _RollingTranData = new ObservableCollection<GetCounterRollingRollTranResult>();
        private ObservableCollection<GetRollTranDtlByTranNoResult> _RollingTranDtlData;
        private ObservableCollection<GetIOUTranForRollingRefResult> _IOUTranForRollingRefLst;
        private ObservableCollection<GetAgentBPlayRollInfoResult> _TelebetCardCodeData;

        public ObservableCollection<GetCounterRollingRollTranResult> RollingTranData {
            get { return _RollingTranData; }
            set { Set(() => RollingTranData, ref _RollingTranData, value); }
        }

        public ObservableCollection<GetRollTranDtlByTranNoResult> RollingTranDtlData {
            get { return _RollingTranDtlData; }
            set { Set(() => RollingTranDtlData, ref _RollingTranDtlData, value); }
        }

        public ObservableCollection<GetIOUTranForRollingRefResult> IOUTranForRollingRefLst {
            get { return _IOUTranForRollingRefLst; }
            set { Set(() => IOUTranForRollingRefLst, ref _IOUTranForRollingRefLst, value); }
        }

        public ObservableCollection<GetAgentBPlayRollInfoResult> TelebetCardCodeData {
            get { return _TelebetCardCodeData; }
            set { Set(() => TelebetCardCodeData, ref _TelebetCardCodeData, value); }
        }

        public List<ChipModel> ChipCodeResult {
            get {
                return SysInfo.ChipList.Where(q => LoginInfo.wChipCodeAvailable.Contains(q.wChipCode) && q.wCompNo == LoginInfo.wCompNo).ToList();
            }
            set { }
        }

        private List<RollComboModel> _RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo).ToList();
        public List<RollComboModel> RollComboLst {
            get {
                //_ManilaCompRollComboLst = SysInfo.ManilaCompRollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && q.wShowType == (string.IsNullOrEmpty(wBPlayRefNo) ? "" : "B")).ToList();
                return _RollComboLst;
            }
            set {
                Set(() => RollComboLst, ref _RollComboLst, value);
            }
        }

        private List<CurrencyModel> _SettleCurrCodeList;
        public List<CurrencyModel> SettleCurrCodeList {
            get {
                return _SettleCurrCodeList;
            }

            set {
                Set(() => SettleCurrCodeList, ref _SettleCurrCodeList, value);
            }
        }

        private GetIOUTranForRollingRefResult _IOURecordSelected;
        public GetIOUTranForRollingRefResult IOURecordSelected {
            get { return _IOURecordSelected; }
            set {
                Set(() => IOURecordSelected, ref _IOURecordSelected, value);
                if (IOURecordSelected != null) {
                    if ((IsEnableSettleCurrCode && !SettleCurrCodeList.Any(x => x.wCurrCode == IOURecordSelected.wSourceCurrCode) && VisSettleCurrCode == Visibility.Visible) ||
                        (!IsEnableSettleCurrCode && wSettleCurrCode != IOURecordSelected.wSourceCurrCode) && VisSettleCurrCode == Visibility.Visible) {
                        IOURecordSelected.wIsSelected = false;
                        OnClearIOURefNoCommand();
                        ShowMessage(DialogType.Caution, Lang.txtSettleCurrCodeNotMatch);
                    } else {
                        wIOURefNo = IOURecordSelected.wRefNo;

                        string _iouTypeRemark = string.Empty;
                        if (IOURecordSelected.wTranType == "SO")
                            _iouTypeRemark = "M";
                        else if (IOURecordSelected.wTranType == "IO")
                            _iouTypeRemark = "U";
                        else if (IOURecordSelected.wTranType == "CIO")
                            _iouTypeRemark = Lang.RollTypeCodeCIOU;

                        wRollSource = IOURecordSelected.wRollSource;

                        if (VisSettleCurrCode == Visibility.Visible && IsEnableSettleCurrCode) {
                            wSettleCurrCode = IOURecordSelected.wSourceCurrCode;
                        }

                        wRemark = _iouTypeRemark + "#" + wIOURefNo;

                        if ((wCashAmount ?? 0) != 0) {
                            wIsMthInterestRoll = 'Y';
                        }

                        agentStaffName = IOURecordSelected.wBorrower;
                    }
                } else {
                    wRemark = "";
                    agentStaffName = "";
                    wRollSource = "";
                    RaisePropertyChanged("IOURecordSelected");
                }
            }
        }

        private GetCounterRollingRollTranResult _selectedRollTran;
        public GetCounterRollingRollTranResult selectedRollTran {
            get { return _selectedRollTran; }
            set {
                //wRollCombo = value.wChipCode + "|" + value.wCurrCode;
                //if (selectedRollTran == value) return;
                curBatchGuid = "";
                if (value != null && value != _selectedRollTran) {
                    GetRollTranDtlListData(value.wTranNo);
                    if (!string.IsNullOrEmpty(value.wBatchGuid)) {
                        wSetType = false;
                        VisRollingKey = Visibility.Collapsed;
                        VisAddCapital = Visibility.Collapsed;
                        curBatchGuid = value.wBatchGuid;
                        if (IsEnableRollService == "Y") VisEditRollSer = Visibility.Visible;
                        value.wCanCheckout = false;
                    } else {
                        VisRollingKey = Visibility.Visible;
                        VisEditRollSer = Visibility.Collapsed;
                        value.wCanCheckout = true;
                    }
                }

                //----------------------------Log------------------------------------------
                //string _selectedRollTran_string = "";
                //string _value_string = "";
                //if (_selectedRollTran != null) {
                //    _selectedRollTran_string = string.Concat(_selectedRollTran.wAgentCode, " ", _selectedRollTran.wCardCode);
                //}
                //if (value != null) {
                //    _value_string = string.Concat(value.wAgentCode, " ", value.wCardCode);
                //}

                //LogFatal(
                //"\r\n" +
                //string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                //string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                //string.Concat("\r\n Process : ", " selectedRollTran Change") +
                //string.Concat("\r\n Log Guid : ", __Guid) +
                //string.Concat("\r\n Log Agent : ", UcAgentVM.wAgentCode, " ", UcAgentVM.wCardCode) +

                //string.Concat("\r\n Log _selectedRollTran : ", _selectedRollTran_string) +
                //string.Concat("\r\n Log value : ", _value_string) +

                //"\r\n"
                //);
                //----------------------------Log------------------------------------------

                Set(() => selectedRollTran, ref _selectedRollTran, value);

                //Run_ResetCommand();
                if (selectedRollTran != null) {
                    if (UcAgentVM.AgentData == null || UcAgentVM.AgentData.wAgentCodeIn != selectedRollTran.wAgentCodeIn || UcAgentVM.wCardCode != selectedRollTran.wCardCode) {
                        UcAgentVM.IsLoadingAgentInfo = true;
                        UcAgentVM.wAgentCode = selectedRollTran.wAgentCode;
                        UcAgentVM.wCardCode = selectedRollTran.wCardCode;
                        UcAgentVM.wAgentCodeIn = ""; //This is will fire GetAgentInfo()

                        //__UcWriteTempCardVM.wCardCode = selectedRollTran.wCardCode;
                        //__UcWriteTempCardVM.wAgentCode = selectedRollTran.wAgentCode;
                        //__UcWriteTempCardVM.wCName = selectedRollTran.wCName;
                        //if (UcAgentVM.AgentFurtherData != null)
                        //    __UcWriteTempCardVM.wCardNo = UcAgentVM.AgentFurtherData.wCardNo;
                    }
                    wOperateRefNo = selectedRollTran.wOperateRefNo;
                    wForeignRefNo = selectedRollTran.wForeignRefNo;
                    wBPlayRefNo = selectedRollTran.wBPlayRefNo;
                    _UcCompanyCurrVM.wCurrCode = selectedRollTran.wCurrCode;
                    wChipCode = selectedRollTran.wChipCode;
                    wPlayType = selectedRollTran.wPlayType;
                    wShowType = selectedRollTran.wShowType;
                    wIsLocalCapital = selectedRollTran.wIsLocalCapital ?? 'N';
                    wIsSkipNation = (selectedRollTran.wIsSkipNation ?? 'N').ToString();
                    // Replaced by rolltran one, so that can read dtl async
                    //if (RollingTranDtlData != null) {
                    //    if (RollingTranDtlData.Count > 0) {
                    //        wIsLocalCapital = RollingTranDtlData.OrderBy(q => q.wSeqNo).FirstOrDefault().wIsLocalCapital;
                    //    }
                    //}

                    wRollCombo = selectedRollTran.wChipCode + "|" + selectedRollTran.wCurrCode;
                    wSettleCurrCode = selectedRollTran.wSettleCurrCode;
                    ResetDetail();
                }
            }
        }

        private List<GetRollingCenterLstResult> __getRollingCenterLst;
        public List<GetRollingCenterLstResult> GetRollingCenterLst {
            get { return __getRollingCenterLst; }
            set { Set(() => GetRollingCenterLst, ref __getRollingCenterLst, value); }
        }
        #endregion

        #region Get Set
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Location, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                }
                return _spvm;
            }
        }

        private UcAgentViewModel _UcAgentVM;

        public UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd) { IncludeTerminate = "I" };
                    _UcAgentVM.isUseCardCode = true;
                    _UcAgentVM.IsShowAgentRemark = false;
                    _UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }

        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "AgentData" || e.PropertyName == "wCardCode") {
                if (UcAgentVM.IsLoadingAgentInfo && e.PropertyName == "wCardCode") {
                    return;
                } else {
                    UcAgentVM.IsLoadingAgentInfo = false;
                }
                String _ucAgentVM_AgentData_wAgentCodeIn = UcAgentVM.AgentData == null ? "" : UcAgentVM.AgentData.wAgentCodeIn;

                __Guid = GenGuid(__GuidType);

                if ((UcAgentVM.wCardCode ?? "").ToUpper().Contains("R") && RollComboLst.Where(q => q.wCurrCode == "CNY").Count() > 0) {
                    _UcCompanyCurrVM.wCurrCode = "CNY";
                    var _qRollCompBo = RollComboLst.Where(w => w.wCurrCode == _UcCompanyCurrVM.wCurrCode);
                } else {
                    wRollCombo = "";
                }

                //send message
                if (LoginInfo.wIsCounter && UcAgentVM.AgentData != null) {
                    Func.SendMoniterMessage(new DualMonDataModel() {
                        wAgentCode = UcAgentVM.AgentData.wAgentCode + UcAgentVM.wCardCode,
                        wAgentCName = UcAgentVM.AgentData.wCName,
                        wType = "ROLLING",
                        wAmount = null,
                        wChipCode = null,
                        wCurrCode = null,
                        wTotalAmount = null,
                        wCurDateTime = DateTime.UtcNow.AddHours(8)
                    });

                    if (e.PropertyName == "AgentData") {
                        PostIPad3Bo(IPAD3BOType.Post_Profile, new Ipad3Bo_PostAgentProfileActionModel() {
                            pdevice = LoginInfo.wDevice,
                            ptoken = "",
                            wAccountType = UcAgentVM.AgentData.wAccountType,
                            wAgentCodeIn = UcAgentVM.AgentData.wAgentCodeIn,
                            wAgentCode = UcAgentVM.AgentData.wAgentCode + UcAgentVM.wCardCode,
                            wCName = UcAgentVM.AgentData.wCName,
                            pGender = UcAgentVM.AgentData.wSex.ToString(),
                            wLanguage = UcAgentVM.AgentData.wLang1,
                            pAgentType_AP = "A"

                        });
                    }
                }

                UcAgentRollingInfoVM.wCardCode = UcAgentVM.wCardCode;
                UcAgentRollingInfoVM.wAgentCodeIn = _ucAgentVM_AgentData_wAgentCodeIn;

                if (SelectedRollCombo == null) {
                    GetIOUTranForRollingRefData(_UcCompanyVM.wCompNo, _ucAgentVM_AgentData_wAgentCodeIn, UcAgentVM.wCardCode, _UcCompanyCurrVM.wCurrCode);
                } else {
                    GetIOUTranForRollingRefData(_UcCompanyVM.wCompNo, _ucAgentVM_AgentData_wAgentCodeIn, UcAgentVM.wCardCode, SelectedRollCombo.wIOUCurrCode);
                }

                if (UcAgentVM.AgentData != null) {
                    ResetDetail();
                    agentStaffName = string.Empty;

                    //__UcWriteTempCardVM.wCardCode = UcAgentVM.wCardCode;
                    //__UcWriteTempCardVM.wAgentCode = string.IsNullOrEmpty(UcAgentVM.AgentData.wAgentCode_Old) ? UcAgentVM.AgentData.wAgentCode : UcAgentVM.AgentData.wAgentCode_Old;
                    //__UcWriteTempCardVM.wCName = UcAgentVM.AgentData.wCName;
                }

                wIsSkipNation = "N";
                _ProvinceCode_Org = "";
                _CountyCode_Org = "";
                _CityCode_Org = "";
                //UcNationVM.StartAddressList = new AddressList {
                //    CountryCode = string.Empty,
                //    CityCode = string.Empty,
                //    CountyCode = string.Empty,
                //    ProvinceCode = string.Empty
                //};
                //UcNationVM.VisDetail = Visibility.Collapsed;
                UcNationVM.LoadNationData(string.Empty, string.Empty, string.Empty, string.Empty);

                if (UcAgentVM.AgentData != null && IsSysEnableNationVM) {
                    if (UcAgentVM.AgentData.wIsOtherLineGrp == 'Y') {
                        IsEnableNationVM = false;
                        IsNationVMVisibility = Visibility.Collapsed;
                    } else {
                        IsEnableNationVM = true;
                        IsNationVMVisibility = Visibility.Visible;
                    }

                    //if (IsSysEnableNationVM && IsEnableNationVM) {
                    LoadAgentExt(UcAgentVM.AgentData.wAgentCodeIn);
                    //}
                }

                SearchByRollingTranData();

                //OP#24155，轉碼時，符合設定需要顯示提示,2019-01-04
                //LoadAgentProfileAppsSetting(UcAgentVM.AgentData == null ? null : UcAgentVM.AgentData.wAgentCodeIn);

                //OP#30229 20190625 帪房轉碼電話通知 界面加红色文字提示
                LoadAgentProfileConditionSet(UcAgentVM.AgentData == null ? null : UcAgentVM.AgentData.wAgentCodeIn);

                //OP#30229 R#59372 20190617 帪房出碼電話通知 界面加红色文字提示
                LoadAgentProfileOverdueMarkerSet(UcAgentVM.AgentData == null ? null : UcAgentVM.AgentData.wAgentCodeIn);
            }

            if (new string[] { "AgentData", "wAgentCodeIn", "wCardCode", "wRealCardCode" }.Contains(e.PropertyName)) {
                //LogFatal("\r\n" + LoginInfo.wLoginGuid + "    " + DateTime.UtcNow.AddHours(8) + " UcAgentVM_PropertyChanged " + e.PropertyName + "  " + UcAgentVM.wAgentCode + UcAgentVM.wCardCode);

                LogFatal(
                    "\r\n" +
                    string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                    string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                    string.Concat("\r\n Process : ", " UcAgentVM_PropertyChanged ", e.PropertyName) +
                    string.Concat("\r\n Log Guid : ", __Guid) +
                    string.Concat("\r\n Log Agent : ", UcAgentVM.wAgentCode, " ", UcAgentVM.wCardCode) +
                    "\r\n"
                    );
            }

            //if (e.PropertyName == "AgentFurtherData") {
            //    __UcWriteTempCardVM.wCardNo = UcAgentVM.AgentFurtherData.wCardNo;
            //}

            if (e.PropertyName == "wIsEnabled") {
                RaisePropertyChanged("IsEnableResetButton");
            }
        }

        private UcCompanyViewModel _UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowLocation = false;
                    //_UcCompanyVM.IsShowAllCompany = true;
                    _UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                    _UcCompanyVM.IsShowComp = true;
                }
                return _UcCompanyVM;
            }
        }

        private UcDateShiftViewModel _UcDateShiftVM;

        public UcDateShiftViewModel UcDateShiftVM {
            get {
                if (_UcDateShiftVM == null) {
                    _UcDateShiftVM = new UcDateShiftViewModel();
                    _UcDateShiftVM.wShift = LoginInfo.wInputShift;
                    _UcDateShiftVM.wDate = LoginInfo.wInputDate;
                }
                return _UcDateShiftVM;
            }
        }

        private UcCompanyViewModel _UcCompanyCurrVM;

        public UcCompanyViewModel UcCompanyCurrVM {
            get {
                if (_UcCompanyCurrVM == null) {
                    _UcCompanyCurrVM = new UcCompanyViewModel();
                    //if (LoginInfo.wCompLocationGrp == "mac01") {
                    //   _UcCompanyCurrVM.CurrCodeResult.Add(
                    //        Share.Global.OptionLst.CurrCodeLst.Options.Where(q => q.Key == "CNY").FirstOrDefault());
                    //}
                    _UcCompanyCurrVM.IsShowLocation = false;
                    _UcCompanyCurrVM.IsShowComp = false;
                    _UcCompanyCurrVM.IsShowCage = false;
                    _UcCompanyCurrVM.IsShowDropDownComp = true;
                    _UcCompanyCurrVM.IsShowAllCurrency = false;
                    _UcCompanyCurrVM.IsShowCurrCode = true;
                    _UcCompanyCurrVM.wCompNo = LoginInfo.wCompNo;
                    _UcCompanyCurrVM.wCurrCode = LoginInfo.wCurrCode;
                }
                return _UcCompanyCurrVM;
            }
        }

        private UcCardReadViewModel __UcCardReadVM = null;
        public UcCardReadViewModel UcCardReadVM {
            get {
                if (__UcCardReadVM == null) {
                    __UcCardReadVM = new UcCardReadViewModel();
                    __UcCardReadVM.CardReadContent = Lang.btnReadCard + "(F6)";
                    __UcCardReadVM.ReadType = CardReader.ENUM_CODE_TYPE.AGENT;
                    __UcCardReadVM.PropertyChanged += __ucCardReadVM_PropertyChanged;
                }
                return __UcCardReadVM;
            }
        }

        void __ucCardReadVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (__UcCardReadVM.CardReadResult.ContainsKey(CardReader.ENUM_CODE_TYPE.AGENT)) {
                string _agentCode = __UcCardReadVM.CardReadResult[CardReader.ENUM_CODE_TYPE.AGENT];
                //UcAgentVM.wAgentCode = _agentCode;
                LogFatal("\r\n" + LoginInfo.wLoginGuid + "    " + DateTime.UtcNow.AddHours(8) + " __ucCardReadVM_PropertyChanged " + UcAgentVM.wAgentCode + " > " + _agentCode);
                UcAgentVM.OnGetAgentCommand(_agentCode);
                //ShowMessage(DialogType.Information, _agentCode);
                //UcAgentVM.wAgentCodeIn = "";
            }
        }

        //private UcWriteTempCardViewModel __UcWriteTempCardVM = null;
        //public UcWriteTempCardViewModel UcWriteTempCardVM {
        //    get {
        //        if (__UcWriteTempCardVM == null) {
        //            __UcWriteTempCardVM = new UcWriteTempCardViewModel();
        //            __UcWriteTempCardVM.WriteTempCardContent = Lang.btnWriteTempCard + "(F7)";
        //            __UcWriteTempCardVM.ReadType = CardReader.ENUM_CODE_TYPE.AGENT;
        //            //_UcWriteTempCardVM.AgentData = UcAgentVM.AgentData;
        //            //_UcWriteTempCardVM.wCardCode = UcAgentVM.wCardCode;
        //            //__ucWriteTempCardVM.PropertyChanged += __ucCardReadVM_PropertyChanged;
        //        }
        //        return __UcWriteTempCardVM;
        //    }
        //}

        private UcAgentRollingInfoViewModel _UcAgentRollingInfoVM;

        public UcAgentRollingInfoViewModel UcAgentRollingInfoVM {
            get {
                if (_UcAgentRollingInfoVM == null) {
                    _UcAgentRollingInfoVM = new UcAgentRollingInfoViewModel();
                    _UcAgentRollingInfoVM.PropertyChanged += UcAgentRollingInfoVM_PropertyChanged;
                }
                return _UcAgentRollingInfoVM;
            }
        }

        void UcAgentRollingInfoVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wRollTranRolling" && !__skipCheckAddCapital) {
                if (UcAgentRollingInfoVM.wRollTranRolling != decimal.Zero || !string.IsNullOrEmpty(curBatchGuid)) {
                    wSetType = false;
                    IsRollingAmountFocus = false;
                    IsRollingAmountFocus = true;
                } else {
                    wSetType = true;
                    IsRollingCapitalAmountFocus = false;
                    IsRollingCapitalAmountFocus = true;
                }
            }
        }

        private string _wOperateRefNo;
        public string wOperateRefNo {
            get { return _wOperateRefNo; }
            set {
                Set(() => wOperateRefNo, ref _wOperateRefNo, value);
            }
        }

        private string _wForeignRefNo;
        public string wForeignRefNo {
            get { return _wForeignRefNo; }
            set {
                Set(() => wForeignRefNo, ref _wForeignRefNo, value);
            }
        }

        private string _wBPlayRefNo;
        public string wBPlayRefNo {
            get { return _wBPlayRefNo; }
            set {
                Set(() => wBPlayRefNo, ref _wBPlayRefNo, value);
                wShowType = (string.IsNullOrEmpty(wBPlayRefNo) ? "" : "B");
                //RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == UcCompanyVM.wCompNo && q.wShowType == (string.IsNullOrEmpty(wBPlayRefNo) ? "" : "B") && q.wPlayType == wPlayType).ToList();

                LogFatal(
                "\r\n" +
                string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                string.Concat("\r\n Process : ", " wBPlayRefNo Change") +
                string.Concat("\r\n Log Guid : ", __Guid) +
                string.Concat("\r\n Log Agent : ", UcAgentVM.wAgentCode, " ", UcAgentVM.wCardCode) +
                string.Concat("\r\n Log wChipCode : ", wChipCode) +
                string.Concat("\r\n Log wCurrCode : ", UcCompanyCurrVM.wCurrCode) +
                string.Concat("\r\n Log RollCombo : ", wRollCombo) +
                string.Concat("\r\n Log wBPlayRefNo : ", wBPlayRefNo) +
                "\r\n"
                );

            }
        }

        private string _wRemark;
        public string wRemark {
            get { return _wRemark; }
            set {
                Set(() => wRemark, ref _wRemark, value);
            }
        }

        private char _wIsMthInterestRoll = 'N';
        public char wIsMthInterestRoll {
            get { return _wIsMthInterestRoll; }
            set {
                Set(() => wIsMthInterestRoll, ref _wIsMthInterestRoll, value);
            }
        }

        private char _wIsLocalCapital = 'N';
        public char wIsLocalCapital {
            get { return _wIsLocalCapital; }
            set {
                Set(() => wIsLocalCapital, ref _wIsLocalCapital, value);
            }
        }

        private string _wIsCustType = "N";
        public string wIsCustType {
            get { return _wIsCustType; }
            set {
                Set(() => wIsCustType, ref _wIsCustType, value);
            }
        }

        private string _agentStaffName;

        public string agentStaffName {
            get { return _agentStaffName; }
            set {
                Set(() => agentStaffName, ref _agentStaffName, value);
            }
        }

        private decimal? _wAmount;
        public decimal? wAmount {
            get { return _wAmount; }
            set {
                Set(() => wAmount, ref _wAmount, value);
            }
        }

        private bool _IsEnableAmount = true;
        public bool IsEnableAmount {
            get { return _IsEnableAmount; }
            set {
                Set(() => IsEnableAmount, ref _IsEnableAmount, value);
            }
        }

        private decimal? _wShareCreditAmount;
        public decimal? wShareCreditAmount {
            get { return _wShareCreditAmount; }
            set {
                Set(() => wShareCreditAmount, ref _wShareCreditAmount, value);
            }
        }

        private decimal? _wCashAmount;

        public decimal? wCashAmount {
            get { return _wCashAmount; }
            set {
                Set(() => wCashAmount, ref _wCashAmount, value);
                if ((value ?? 0) == decimal.Zero)
                    wIsMthInterestRoll = 'N';

                if (IOURecordSelected != null && (value ?? 0) != decimal.Zero) {
                    wIsMthInterestRoll = 'Y';
                }
            }
        }

        private decimal? _wIOUAmount;

        public decimal? wIOUAmount {
            get { return _wIOUAmount; }
            set {
                Set(() => wIOUAmount, ref _wIOUAmount, value);
            }
        }

        private decimal? _wCIOUAmount;

        public decimal? wCIOUAmount {
            get { return _wCIOUAmount; }
            set {
                Set(() => wCIOUAmount, ref _wCIOUAmount, value);
            }
        }

        private decimal? _wMTHINTUAmount;

        public decimal? wMTHINTAmount {
            get { return _wMTHINTUAmount; }
            set {
                Set(() => wMTHINTAmount, ref _wMTHINTUAmount, value);
            }
        }

        private int _nuPrtPage;

        public int nuPrtPage {
            get { return _nuPrtPage; }
            set {
                Set(() => nuPrtPage, ref _nuPrtPage, value);
            }
        }
        private int _nuPrtRow;
        public int nuPrtRow {
            get { return _nuPrtRow; }
            set {
                Set(() => nuPrtRow, ref _nuPrtRow, value);
            }
        }

        private string _wIOURefNo;
        public string wIOURefNo {
            get { return _wIOURefNo; }
            set {
                Set(() => wIOURefNo, ref _wIOURefNo, value);
            }
        }

        private string _wChipCode;
        public string wChipCode {
            get { return _wChipCode; }
            set {
                Set(() => wChipCode, ref _wChipCode, value);

                LogFatal(
                "\r\n" +
                string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                string.Concat("\r\n Process : ", " wChipCode Change") +
                string.Concat("\r\n Log Guid : ", __Guid) +
                string.Concat("\r\n Log Agent : ", UcAgentVM.wAgentCode, " ", UcAgentVM.wCardCode) +
                string.Concat("\r\n Log wChipCode : ", wChipCode) +
                string.Concat("\r\n Log wCurrCode : ", UcCompanyCurrVM.wCurrCode) +
                string.Concat("\r\n Log RollCombo : ", wRollCombo) +
                "\r\n"
                );
            }
        }

        private string _wPlayType;
        public string wPlayType {
            get { return _wPlayType == null ? "" : _wPlayType; }
            set {
                Set(() => wPlayType, ref _wPlayType, value);
                wShowType = (string.IsNullOrEmpty(wBPlayRefNo) ? "" : "B");
                //RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == UcCompanyVM.wCompNo && q.wShowType == (string.IsNullOrEmpty(wBPlayRefNo) ? "" : "B") && q.wPlayType == wPlayType).ToList();
                //wRollCombo = (wRollCombo == null) ? ((RollComboLst == null) ? null : RollComboLst.Select(s => s.wRollCombo).FirstOrDefault()) : wRollCombo;
            }
        }

        private long? _wTelbSessionID;
        public long? wTelbSessionID {
            get { return _wTelbSessionID; }
            set {
                Set(() => wTelbSessionID, ref _wTelbSessionID, value);
            }
        }

        private long _wTelebetRid;
        public long wTelebetRid {
            get { return _wTelebetRid; }
            set {
                Set(() => wTelebetRid, ref _wTelebetRid, value);
            }
        }

        private string _wTelbType;
        public string wTelbType {
            get { return _wTelbType; }
            set {
                Set(() => wTelbType, ref _wTelbType, value);
            }
        }

        private string _wTelbCustomerID;
        public string wTelbCustomerID {
            get { return _wTelbCustomerID; }
            set {
                Set(() => wTelbCustomerID, ref _wTelbCustomerID, value);
            }
        }

        private string _wExtNo;
        public string wExtNo {
            get { return _wExtNo; }
            set {
                Set(() => wExtNo, ref _wExtNo, value);
            }
        }

        private string _wCreditType;
        public string wCreditType {
            get { return _wCreditType; }
            set {
                Set(() => wCreditType, ref _wCreditType, value);
            }
        }

        private long _wCustomerRID;
        public long wCustomerRID {
            get { return _wCustomerRID; }
            set {
                Set(() => wCustomerRID, ref _wCustomerRID, value);
            }
        }

        private string _curBatchGuid;
        public string curBatchGuid {
            get { return _curBatchGuid; }
            set {
                Set(() => curBatchGuid, ref _curBatchGuid, value);
            }
        }

        private bool _isAllSelectRollModeComp;
        public bool isAllSelectRollModeComp {
            get { return _isAllSelectRollModeComp; }
            set {
                Set(() => isAllSelectRollModeComp, ref _isAllSelectRollModeComp, value);
            }
        }
        private RollComboModel _SelectedRollCombo;
        public RollComboModel SelectedRollCombo {
            get { return _SelectedRollCombo; }
            set {
                Set(() => SelectedRollCombo, ref _SelectedRollCombo, value);
                if (value != null) {
                    UcCompanyCurrVM.wCurrCode = value.wCurrCode;
                    wChipCode = value.wChipCode;
                }

                LogFatal(
                "\r\n" +
                string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                string.Concat("\r\n Process : ", " SelectedRollCombo Change") +
                string.Concat("\r\n Log Guid : ", __Guid) +
                string.Concat("\r\n Log Agent : ", UcAgentVM.wAgentCode, " ", UcAgentVM.wCardCode) +
                string.Concat("\r\n Log wChipCode : ", wChipCode) +
                string.Concat("\r\n Log wCurrCode : ", UcCompanyCurrVM.wCurrCode) +
                string.Concat("\r\n Log RollCombo : ", wRollCombo) +
                "\r\n"
                );
            }
        }

        private string _wRollCombo = "";// LoginInfo.wCurrCode + "|" + LoginInfo.wCurrCode;
        public string wRollCombo {
            get { return _wRollCombo; }
            set {
                Set(() => wRollCombo, ref _wRollCombo, value);

                if (RollComboLst.Where(q => q.wRollCombo == wRollCombo).Any()) {
                    SelectedRollCombo = RollComboLst.Where(q => q.wRollCombo == wRollCombo && q.wPlayType == (wPlayType ?? "")).FirstOrDefault();

                    List<CurrencyModel> _rtn = new List<CurrencyModel>();

                    //mRollCombo, wSettleCurrCode, 韓人揀果個交易貨幣要睇返呢個feild

                    if (SysInfo.RollCombo != null && !string.IsNullOrEmpty(wRollCombo)) {
                        string[] wSettleCurrCodeList = SysInfo.RollCombo.Where(r => r.wRollCombo == wRollCombo).FirstOrDefault().wSettleCurrCode.Split(',');
                        SettleCurrCodeList = SysInfo.CurrencyList.Where(x => wSettleCurrCodeList.Contains(x.wCurrCode)).ToList();
                    }

                    RaisePropertyChanged("UcCompanyCurrVM");
                    RaisePropertyChanged("wChipCode");
                    RaisePropertyChanged("SettleCurrCodeList");
                    if (SelectedRollCombo == null) {
                        GetIOUTranForRollingRefData(_UcCompanyVM.wCompNo, UcAgentVM.wAgentCodeIn, UcAgentVM.wCardCode, UcCompanyCurrVM.wCurrCode);
                    } else {
                        GetIOUTranForRollingRefData(_UcCompanyVM.wCompNo, UcAgentVM.wAgentCodeIn, UcAgentVM.wCardCode, SelectedRollCombo.wIOUCurrCode);
                    }

                    if (IsEnableSettleCurrCode) {
                        wSettleCurrCode = _UcCompanyCurrVM.wCurrCode;
                    }
                    RaisePropertyChanged("wSettleCurrCode");

                }

                LogFatal(
                "\r\n" +
                string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                string.Concat("\r\n Process : ", " wRollCombo Change") +
                string.Concat("\r\n Log Guid : ", __Guid) +
                string.Concat("\r\n Log Agent : ", UcAgentVM.wAgentCode, " ", UcAgentVM.wCardCode) +
                string.Concat("\r\n Log wChipCode : ", wChipCode) +
                string.Concat("\r\n Log wCurrCode : ", UcCompanyCurrVM.wCurrCode) +
                string.Concat("\r\n Log RollCombo : ", wRollCombo) +
                "\r\n"
                );
            }
        }

        private string _wSettleCurrCode = "";
        public string wSettleCurrCode {
            get { return _wSettleCurrCode; }
            set {
                Set(() => wSettleCurrCode, ref _wSettleCurrCode, value);
            }
        }

        private bool __IsRollingAmountFocus = false;
        public bool IsRollingAmountFocus {
            get { return __IsRollingAmountFocus; }
            set { Set(() => IsRollingAmountFocus, ref __IsRollingAmountFocus, value); }
        }

        private bool __IsRollingCapitalAmountFocus = false;
        public bool IsRollingCapitalAmountFocus {
            get { return __IsRollingCapitalAmountFocus; }
            set { Set(() => IsRollingCapitalAmountFocus, ref __IsRollingCapitalAmountFocus, value); }
        }

        private ObservableCollection<RollSourceModel> _IOUSourceOptList = new ObservableCollection<RollSourceModel>(RollSource.Options_RollSource_All);
        public ObservableCollection<RollSourceModel> IOUSourceOptList {
            get { return _IOUSourceOptList; }
            set { Set(() => IOUSourceOptList, ref _IOUSourceOptList, value); }
        }

        private string _wRollSource = "";
        public string wRollSource {
            get { return _wRollSource; }
            set {
                Set(() => wRollSource, ref _wRollSource, value);

                wShareCreditAmount = null;
                wCashAmount = null;
                wCIOUAmount = null;
                wIOUAmount = null;
                wMTHINTAmount = null;

                switch (value) {
                    case "CAPITAL":
                    case "CAPITAL_M":
                    case "CREDIT":
                    case "HOLD_COMM":
                    case "MTHINT_M":
                    case "TIMELY":
                        wShareCreditAmount = IOURecordSelected.wAmount;
                        break;
                    case "HOLD_STORE":
                        wCashAmount = IOURecordSelected.wAmount;
                        break;
                    case "IOU":
                    case "POKER":
                        wIOUAmount = IOURecordSelected.wAmount;
                        break;
                    case "CIO":
                    case "HOLD_MAXIOU":
                        wCIOUAmount = IOURecordSelected.wAmount;
                        break;
                    case "MTHINT":
                        wMTHINTAmount = IOURecordSelected.wAmount;
                        break;
                    default:
                        break;
                }

            }
        }

        private bool _IsDtlBusy;
        public bool IsDtlBusy { get { return _IsDtlBusy; } set { Set(() => IsDtlBusy, ref _IsDtlBusy, value); } }


        private bool _wSetType = true;
        public bool wSetType {
            get { return _wSetType; }
            set {
                Set(() => wSetType, ref _wSetType, value);
                if (wSetType && string.IsNullOrEmpty(curBatchGuid)) {
                    VisAddCapital = Visibility.Visible;
                    VisSumAmount = Visibility.Collapsed;
                } else {
                    VisAddCapital = Visibility.Collapsed;
                    VisSumAmount = Visibility.Visible;
                }
            }
        }

        private RichTextBox _rtbPrintContent;
        public RichTextBox rtbPrintContent {
            get { return _rtbPrintContent; }
            set {
                Set(() => rtbPrintContent, ref _rtbPrintContent, value);
            }
        }

        private string _rtbPrintContenttxt;
        public string rtbPrintContenttxt {
            get { return _rtbPrintContenttxt; }
            set {
                Set(() => rtbPrintContenttxt, ref _rtbPrintContenttxt, value);
            }
        }

        private char _wPassShowTypeCheck = 'N';
        public char wPassShowTypeCheck {
            get { return _wPassShowTypeCheck; }
            set {
                Set(() => wPassShowTypeCheck, ref _wPassShowTypeCheck, value);
            }
        }

        private string __wShowType;
        public string wShowType {
            get { return __wShowType; }
            set {
                if (ParamIn is Model.RollingModel) {
                    if (((Model.RollingModel)ParamIn).bFlowCd == "GroupMarker" || ((Model.RollingModel)ParamIn).bFlowCd == "TelbGroupMarker") {
                        value = "BG";
                    } else if (((Model.RollingModel)ParamIn).bFlowCd == "PropsChip") {
                        //2019-02-23 OP#25666 加上EC， NEB兩個籌碼處理
                        //if (((Model.RollingModel)ParamIn).wChipCode.Contains("EB") || ((Model.RollingModel)ParamIn).wChipCode.Contains("TB") || ((Model.RollingModel)ParamIn).wChipCode.Contains("EC") || ((Model.RollingModel)ParamIn).wChipCode.Contains("NEB")) {
                        //    value = "BE";
                        //} else if (LoginInfo.wCompNo == 51 && ((Model.RollingModel)ParamIn).wChipCode.Contains("HKDCNYB")) {
                        //    //2019-03-29 OP#26437,越南場館的籌碼需要使用HKDCNYB
                        //    value = "BE";
                        //}

                        //2019-04-10  道具碼flow, showtype都設置為BE
                        value = "BE";
                    } else if (((Model.RollingModel)ParamIn).bFlowCd == "SCMv3_PropsChip") {
                        // 道具碼flow, showtype都設置為BE
                        value = "BE";
                    }
                }

                Set(() => wShowType, ref __wShowType, value);
                RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == UcCompanyVM.wCompNo && q.wShowType == wShowType && q.wPlayType == wPlayType).ToList();

            }
        }

        private bool __PrintQRCode = false;
        public bool PrintQRCode {
            get { return __PrintQRCode; }
            set {
                Set(() => PrintQRCode, ref __PrintQRCode, value);
            }
        }

        private UcNationViewModel __UcNationVM;

        public UcNationViewModel UcNationVM {
            get {
                if (__UcNationVM == null) {
                    __UcNationVM = new UcNationViewModel();
                    //__UcNationVM.PropertyChanged += UcNationVMCountry_PropertyChanged;
                    __UcNationVM.IsEnableNation = false;
                }
                return __UcNationVM;
            }
        }

        //private void UcNationVMCountry_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    if (e.PropertyName == "EnteredCountry") {
        //        if (UcNationVM.EnteredCountry != null && AgentExtResult != null) {
        //            if (UcNationVM.EnteredCountry.wCountryCode != "CHN") {
        //                AgentExtResult.wProvinceCode = "";
        //                AgentExtResult.wProvinceDesc = "";
        //                AgentExtResult.wCityCode = "";
        //                AgentExtResult.wCityDesc = "";
        //                AgentExtResult.wCountyCode = "";
        //                AgentExtResult.wCountyDesc = "";
        //                AgentExtResult.wStreetCode = "";
        //                AgentExtResult.wStreetDesc = "";
        //            }
        //        }
        //    }
        //    if (UcNationVM.EnteredProvince != null && AgentExtResult != null) {

        //        AgentExtResult.wProvinceCode = UcNationVM.EnteredProvince.wCountryCode ?? "";
        //        AgentExtResult.wProvinceDesc = UcNationVM.EnteredProvince.wCName ?? "";
        //    }

        //    if (UcNationVM.EnteredCity != null && AgentExtResult != null) {
        //        AgentExtResult.wCityCode = UcNationVM.EnteredCity.wCountryCode ?? "";
        //        AgentExtResult.wCityDesc = UcNationVM.EnteredCity.wCName ?? "";
        //    }

        //    if (UcNationVM.EnteredCounty != null && AgentExtResult != null) {
        //        AgentExtResult.wCountyCode = UcNationVM.EnteredCounty.wCountryCode ?? "";
        //        AgentExtResult.wCountyDesc = UcNationVM.EnteredCounty.wCName ?? "";
        //    }
        //}

        private GetAgentExtByAgentCodeIn_RollingResult _agentExtResult;
        public GetAgentExtByAgentCodeIn_RollingResult AgentExtResult {
            get {
                return _agentExtResult;
            }
            set {
                Set(() => AgentExtResult, ref _agentExtResult, value);
            }

        }

        private string _wIsSkipNation = "N";
        public string wIsSkipNation {
            get { return _wIsSkipNation; }
            set {
                Set(() => wIsSkipNation, ref _wIsSkipNation, value);
            }
        }


        private string __HideColumns = "";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private Visibility _VisRollingKey = Visibility.Visible;
        public Visibility VisRollingKey {
            get { return _VisRollingKey; }
            set {
                Set(() => VisRollingKey, ref _VisRollingKey, value);
            }
        }

        private Visibility _VisNewRollSer = Visibility.Collapsed;
        public Visibility VisNewRollSer {
            get { return _VisNewRollSer; }
            set {
                Set(() => VisNewRollSer, ref _VisNewRollSer, value);
            }
        }

        private Visibility _VisEditRollSer = Visibility.Collapsed;
        public Visibility VisEditRollSer {
            get { return _VisEditRollSer; }
            set {
                Set(() => VisEditRollSer, ref _VisEditRollSer, value);
            }
        }

        public string IsEnableRollService { get { return SysInfo.mSysTable.Where(x => x.wItemCode == "IS_ENABLE_CISCO_TRANSLATE_PWD" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? ""; } }

        private bool _IsRCBusy;
        public bool IsRCBusy { get { return _IsRCBusy; } set { Set(() => IsRCBusy, ref _IsRCBusy, value); } }

        private UcPagerViewModel _UcPagerVM_RC;
        public UcPagerViewModel UcPagerVM_RC {
            get {
                if (_UcPagerVM_RC == null) {
                    _UcPagerVM_RC = new UcPagerViewModel();
                    _UcPagerVM_RC.PageSize = 20;
                    _UcPagerVM_RC.PageNum = 1;
                    _UcPagerVM_RC.PropertyChanged += _UcPagerVM_RC_PropertyChanged;
                }
                return _UcPagerVM_RC;
            }
        }

        private void _UcPagerVM_RC_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadRollingCenter();
                    break;
            }
        }

        private string __tabItemForATATitle;
        public string TabItemForATATitle {
            get { return __tabItemForATATitle; }
            set { Set(() => TabItemForATATitle, ref __tabItemForATATitle, value); }
        }

        private int __tabControlSelectedIndex;
        public int TabControlSelectedIndex {
            get { return __tabControlSelectedIndex; }
            set {
                Set(() => TabControlSelectedIndex, ref __tabControlSelectedIndex, value);
                if (__tabControlSelectedIndex == 1) {
                    LoadRollingCenter();
                }
            }
        }

        #endregion

        #region Set enable
        private bool _isEnableRef;
        public bool isEnableRef {
            get { return _isEnableRef; }
            set {
                Set(() => isEnableRef, ref _isEnableRef, value);
            }
        }

        private bool _isEnableChipCode;
        public bool isEnableChipCode {
            get { return _isEnableChipCode; }
            set { Set(() => isEnableChipCode, ref _isEnableChipCode, value); }
        }

        private bool _IsEnablePlayType = true;

        public bool IsEnablePlayType {
            get { return _IsEnablePlayType; }
            set {
                Set(() => IsEnablePlayType, ref _IsEnablePlayType, value);
            }
        }

        private bool _IsEnableRollCombo = true;

        public bool IsEnableRollCombo {
            get { return _IsEnableRollCombo; }
            set {
                Set(() => IsEnableRollCombo, ref _IsEnableRollCombo, value);
            }
        }

        public bool IsEnableResetButton {
            get { return UcAgentVM.wIsEnabled; }
        }


        private string _SaveStatus = "";

        public string SaveStatus {
            get { return _SaveStatus; }
            set {
                Set(() => SaveStatus, ref _SaveStatus, value);
            }
        }

        public string printQR {
            get {
                return Lang.btnPrintQRCode + "(F8)";
            }
        }

        public bool _IsSysEnableNationVM = false;
        public bool IsSysEnableNationVM {
            get { return _IsSysEnableNationVM; }
            set {
                Set(() => IsSysEnableNationVM, ref _IsSysEnableNationVM, value);
            }
        }

        public bool _IsEnableNationVM = false;
        public bool IsEnableNationVM {
            get { return _IsEnableNationVM; }
            set {
                Set(() => IsEnableNationVM, ref _IsEnableNationVM, value);
            }
        }

        public Visibility _IsNationVMVisibility = Visibility.Visible;
        public Visibility IsNationVMVisibility {
            get { return _IsNationVMVisibility; }
            set {
                Set(() => IsNationVMVisibility, ref _IsNationVMVisibility, value);
            }
        }

        public bool _IsEnableSettleCurrCode = false;
        public bool IsEnableSettleCurrCode {
            get { return _IsEnableSettleCurrCode; }
            set {
                Set(() => IsEnableSettleCurrCode, ref _IsEnableSettleCurrCode, value);
            }
        }

        public bool _IsFlashRollingCentre = false;
        public bool IsFlashRollingCentre {
            get { return _IsFlashRollingCentre; }
            set {
                Set(() => IsFlashRollingCentre, ref _IsFlashRollingCentre, value);
            }
        }
        #endregion

        #region Command
        public RelayCommand ReadCardCommand { get; set; }
        //public RelayCommand WriteTempCardCommand { get; set; }
        public RelayCommand AmountEnterSaveCommand { get; set; }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }



        public void OnReadCardCommand() {
            Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal,
                (ThreadStart)delegate () {
                    __UcCardReadVM.OnReadCardCommand();
                }
            );
        }

        //public void OnWriteTempCardCommand()
        //{
        //    Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal,
        //        (ThreadStart)delegate () {
        //            __UcWriteTempCardVM.OnWriteTempCardCommand();
        //        }
        //    );
        //}

        public override void Run_ResetCommand() {
            __isSaveRolling = false;
            ResetAgent();
            ResetDetail();
            if (selectedRollTran != null)
                selectedRollTran = null;

            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
            LoadRollingCenter();
            base.Run_SearchCommand();
        }



        public override void Run_SaveCommand() {
            _CageUpdateBy = UpdateUserRid;
            int _numOfReader = 0;
            using (CardReader _c = new CardReader()) {
                _numOfReader = _c.GetCardReaderList().Count();
            }
            //if (_numOfReader > 1)
            //    Check_ActionCodeProcess("PLACE_UPDATE", new ModelBase(), "COUNTERROLLING");
            __pRecord = RollingTranData.Where(w => w.wAgentCodeIn == UcAgentVM.wAgentCodeIn && w.wCardCode == UcAgentVM.wCardCode).FirstOrDefault();
            if (__pRecord != null)
                wShowType = __pRecord.wShowType;
            if (wShowType == "BG")
                SaveData_New();
            else
                SaveData();

            base.Run_SaveCommand();
            IOURecordSelected = null;
        }

        public override void Run_SavePrintCommand() {
            _CageUpdateBy = UpdateUserRid;
            int _numOfReader = 0;
            using (CardReader _c = new CardReader()) {
                _numOfReader = _c.GetCardReaderList().Count();
            }
            //if (_numOfReader > 1)
            //    Check_ActionCodeProcess("PLACE_UPDATE", new ModelBase(), "COUNTERROLLING");
            base.Run_SavePrintCommand();
            __isSavePrintSlip = true;
            __pRecord = RollingTranData.Where(w => w.wAgentCodeIn == UcAgentVM.wAgentCodeIn && w.wCardCode == UcAgentVM.wCardCode).FirstOrDefault();
            if (__pRecord != null)
                wShowType = __pRecord.wShowType;
            if (wShowType == "BG")
                SaveData_New();
            else
                SaveData();
            IOURecordSelected = null;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "PLACE_UPDATE") {
                _PlaceUpdateBy = UpdateUserRid;
            }
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.COUNTERROLLING) {
                if (pParam.bType == "ShowNameColumn") { VisNameColumn = true; return; }
            }
        }

        private ICommand _ResetCommand;
        public ICommand ResetCommand {
            get {
                if (_ResetCommand == null)
                    _ResetCommand = new RelayCommand(Run_ResetCommand);
                return _ResetCommand;
            }
        }

        public override void Run_CloseCommand() {

            if (ParamIn is TelebetRollingRequestModel) {
                Run_ResetCommand();
                this.PopupClose();

            }
            base.Run_CloseCommand();
        }

        private ICommand _ClearIOURefNoCommand;
        public ICommand ClearIOURefNoCommand {
            get {
                if (_ClearIOURefNoCommand == null)
                    _ClearIOURefNoCommand = new RelayCommand(OnClearIOURefNoCommand);
                return _ClearIOURefNoCommand;
            }
        }

        private void OnClearIOURefNoCommand() {
            if (IOURecordSelected != null) {
                IOURecordSelected.wIsSelected = false;
                IOURecordSelected = null;
                wIOURefNo = "";
                wIsMthInterestRoll = 'N';
                RaisePropertyChanged("wIOURefNo");
            }
        }

        private ICommand _RemarkEnterSaveCommand;
        public ICommand RemarkEnterSaveCommand {
            get {
                if (_RemarkEnterSaveCommand == null)
                    _RemarkEnterSaveCommand = new RelayCommand(RemarkEnterSave);
                return _RemarkEnterSaveCommand;
            }
        }

        private ICommand _selectedCapitalGrid;
        public ICommand selectedCapitalGrid {
            get {
                if (_selectedCapitalGrid == null) {
                    _selectedCapitalGrid = new RelayCommand<GetCounterRollingRollTranResult>((param) => SelectedCapitalData(param));
                }
                return _selectedCapitalGrid;
            }
        }

        private ICommand _outSideGrid;
        public ICommand outSideGrid {
            get {
                if (_outSideGrid == null) {
                    _outSideGrid = new RelayCommand<GetCounterRollingRollTranResult>((param) => OutSideData(param));
                }
                return _outSideGrid;
            }
        }

        private ICommand _refGrid;
        public ICommand refGrid {
            get {
                if (_refGrid == null) {
                    _refGrid = new RelayCommand<GetCounterRollingRollTranResult>((param) => RefData(param));
                }
                return _refGrid;
            }
        }

        private ICommand __ChangeSetTypeCommand;
        public ICommand ChangeSetTypeCommand {
            get {
                if (__ChangeSetTypeCommand == null) {
                    __ChangeSetTypeCommand = new RelayCommand<string>((param) => ChangeSetType(param));
                }
                return __ChangeSetTypeCommand;
            }
        }


        private ICommand __PopupForeignItemCommand;
        public ICommand PopupForeignItemCommand {
            get {
                if (__PopupForeignItemCommand == null) {
                    __PopupForeignItemCommand = new RelayCommand(() => PopupForeignItem());
                }
                return __PopupForeignItemCommand;
            }
        }

        private ICommand __EditRollingCentreCommand;
        public ICommand EditRollingCentreCommand {
            get {
                if (__EditRollingCentreCommand == null) {
                    __EditRollingCentreCommand = new RelayCommand<object>((param) => OnEditRollingCentre(param));
                }
                return __EditRollingCentreCommand;
            }
        }

        private ICommand _OnBPlayEditCommand;
        public ICommand OnBPlayEditCommand {
            get {
                if (_OnBPlayEditCommand == null) {
                    _OnBPlayEditCommand = new RelayCommand<object>((param) => OnBPlayEdit_Data(param));
                }
                return _OnBPlayEditCommand;
            }
        }

        private ICommand _PrintRollDtlLstBySectionCommand;
        public ICommand PrintRollDtlLstBySectionCommand {
            get {
                if (_PrintRollDtlLstBySectionCommand == null) {
                    _PrintRollDtlLstBySectionCommand = new RelayCommand<object>((param) => PrintRollDtlLstBySection(param));
                }
                return _PrintRollDtlLstBySectionCommand;
            }
        }

        #endregion

        #region Set Visibility
        private Visibility _VisSumAmount = Visibility.Collapsed;
        public Visibility VisSumAmount {
            get { return _VisSumAmount; }
            set { Set(() => VisSumAmount, ref _VisSumAmount, value); }
        }

        private Visibility _VisAddCapital = Visibility.Visible;
        public Visibility VisAddCapital {
            get { return _VisAddCapital; }
            set {
                Set(() => VisAddCapital, ref _VisAddCapital, value);
                if (_VisAddCapital == Visibility.Visible) {
                    if (SelectedRollCombo == null) {
                        GetIOUTranForRollingRefData(_UcCompanyVM.wCompNo, UcAgentVM.wAgentCodeIn, UcAgentVM.wCardCode, _UcCompanyCurrVM.wCurrCode);
                    } else {
                        GetIOUTranForRollingRefData(_UcCompanyVM.wCompNo, UcAgentVM.wAgentCodeIn, UcAgentVM.wCardCode, SelectedRollCombo.wIOUCurrCode);
                    }
                }
            }
        }

        private Visibility _VisbrdPrint = Visibility.Collapsed;
        public Visibility VisbrdPrint {
            get { return _VisbrdPrint; }
            set { Set(() => VisbrdPrint, ref _VisbrdPrint, value); }
        }

        //private Visibility _VisRollCombo = Visibility.Collapsed;
        //public Visibility VisRollCombo {
        //  get { return _VisRollCombo; }
        //  set { Set(() => VisRollCombo, ref _VisRollCombo, value); }
        //}

        private Visibility _VisPlayType = Visibility.Collapsed;
        public Visibility VisPlayType {
            get { //return _VisPlayType;
                return Visibility.Collapsed;
            }
            set { Set(() => VisPlayType, ref _VisPlayType, value); }
        }

        private Visibility _VisCustType = Visibility.Collapsed;
        public Visibility VisCustType {
            get { return _VisCustType; }
            set { Set(() => VisCustType, ref _VisCustType, value); }
        }

        private Visibility _VisSettleCurrCode = Visibility.Collapsed;
        public Visibility VisSettleCurrCode {
            get { return _VisSettleCurrCode; }
            set { Set(() => VisSettleCurrCode, ref _VisSettleCurrCode, value); }
        }

        private string _DockPanelDock = "Right";
        public string DockPanelDock {
            get { return _DockPanelDock; }
            set { Set(() => DockPanelDock, ref _DockPanelDock, value); }
        }


        public bool VisCounterDtl {
            get { return !IsFlow; }
        }

        private bool __IsBeforeMarkerNotify = false;

        public bool IsBeforeMarkerNotify {
            get {
                return __IsBeforeMarkerNotify;
            }
            set {
                Set(() => IsBeforeMarkerNotify, ref __IsBeforeMarkerNotify, value);
            }
        }

        private bool __IsCashInRolling = false;
        public bool IsCashInRolling {
            get {
                return __IsCashInRolling;
            }
            set {
                Set(() => IsCashInRolling, ref __IsCashInRolling, value);
            }
        }
        #endregion

        #region Function

        private async void LoadData(bool pIsAfterSave = false) {
            IsBusy = true;
            try {

                if (ParamIn != null) {
                    LogFatal(
                     "\r\n" +
                     string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                     string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                     string.Concat("\r\n Process : ", " Load Data ") +
                     string.Concat("\r\n Log Guid : ", __Guid) +
                     string.Concat("\r\n Log Agent : ", UcAgentVM.wAgentCode, " ", UcAgentVM.wCardCode) +
                     string.Concat("\r\n Log ParamIn is RollingModel : ", ParamIn is Model.RollingModel ? "TRUE" : "FALSE") +
                     string.Concat("\r\n Log ParamIn AgentCodeIn : ", ParamIn.bAgentCodeIn) +

                     "\r\n"
                     );
                }


                GetRollingTranRt _rt = new GetRollingTranRt() { pCompNo = LoginInfo.wCompNo, pLineGrp = LoginInfo.wLineGrp, pTranNo = "" };
                GetRollingTranRp _u = await __repository.GetRollingTran(_rt);


                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    RollingTranData = new ObservableCollection<GetCounterRollingRollTranResult>(_u.wLst);
                    //_UcPagerVM.RecordCount = CompanyResult.FirstOrDefault().wCageCount ?? 0;
                    //Cannot use __isSaveRolling async call
                    if (!pIsAfterSave)
                        GetRollTranDtlListData(__pTranNo);
                } else {
                    //_UcPagerVM.RecordCount = 0;
                    if (RollingTranData != null)
                        //RollingTranData.Clear();
                        RollingTranData = new ObservableCollection<GetCounterRollingRollTranResult>();

                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

                if (ParamIn is Model.RollingModel) {
                    //Flow
                    string _cardCodeType = "";
                    string _refNo = "";
                    if (((Model.RollingModel)ParamIn).bFlowCd == "Telebet") {
                        _cardCodeType = "TELEBET";
                        _refNo = ((Model.RollingModel)ParamIn).wTelebetRid.ToString();
                        __GuidType = "TRL";

                    } else if (((Model.RollingModel)ParamIn).bFlowCd == "TelebetB") {

                        _cardCodeType = ((Model.RollingModel)ParamIn).wCurrCode == "CNY" ? "BPLAY_CNY" : "BPLAY";

                        _refNo = ((Model.RollingModel)ParamIn).wBPlayRefNo;
                        __GuidType = "TBR";

                    } else if (((Model.RollingModel)ParamIn).bFlowCd == "BPlay") {
                        _cardCodeType = ((Model.RollingModel)ParamIn).wCurrCode == "CNY" ? "BPLAY_CNY" : "BPLAY";

                        _refNo = ((Model.RollingModel)ParamIn).wBPlayRefNo;
                        __GuidType = "BRL";
                    } else if (((Model.RollingModel)ParamIn).bFlowCd == "CustExtRoll") {
                        _cardCodeType = "CUSTEXT";
                        _refNo = ((Model.RollingModel)ParamIn).wCustExternalRollRowID.ToString();
                        __GuidType = "CER";
                    } else if (((Model.RollingModel)ParamIn).bFlowCd == "GroupMarker") {
                        _cardCodeType = ((Model.RollingModel)ParamIn).wCurrCode == "CNY" ? "BPLAY_CNY" : "BPLAY";
                        __GuidType = "BGM";
                    }

                    if (((Model.RollingModel)ParamIn).bFlowCd == "BPlay" && IsSysEnableNationVM) {
                        IsEnableNationVM = true;
                        IsNationVMVisibility = Visibility.Visible;
                    } else {
                        IsSysEnableNationVM = false;
                        IsNationVMVisibility = Visibility.Collapsed;
                    }

                    Base.BaseService.GetCardCodeRp _lst = await GetCardCode(new Base.BaseService.GetCardCodeRt() {
                        pCompNo = ((Model.RollingModel)ParamIn).wCompNo,
                        pAgentCodeIn = ParamIn.bAgentCodeIn,
                        pRefNo = _refNo,
                        pType = _cardCodeType
                    });


                    UcAgentVM.wCardCode = _lst.wLst.FirstOrDefault().wCardCode;
                    UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                    UcAgentVM.wIsEnabled = _lst.wLst.FirstOrDefault().wIsNewCode == 'Y';
                    wPlayType = LoginInfo.wAllSelectRollModeCompNo.Contains(((Model.RollingModel)ParamIn).wCompNo.ToString()) ? ((Model.RollingModel)ParamIn).wPlayType : null;

                    if (((Model.RollingModel)ParamIn).bFlowCd == "BPlay" || ((Model.RollingModel)ParamIn).bFlowCd == "TelebetB") {
                        wBPlayRefNo = ((Model.RollingModel)ParamIn).wBPlayRefNo;
                    }

                    string _isSecretPlay = ((Model.RollingModel)ParamIn).wIsSecretPlay ?? "N";
                    string _chipCode = ((Model.RollingModel)ParamIn).wChipCode;
                    string _currCode = ((Model.RollingModel)ParamIn).wCurrCode;
                    string _showType = string.IsNullOrEmpty(wBPlayRefNo) ? "" : "B";
                    wShowType = string.IsNullOrEmpty(wBPlayRefNo) ? "" : "B";
                    UcCompanyCurrVM.wCurrCode = _currCode;
                    wChipCode = _chipCode;


                    if (((Model.RollingModel)ParamIn).bFlowCd == "Telebet" || ((Model.RollingModel)ParamIn).bFlowCd == "TelebetB") {
                        _showType = (((Model.RollingModel)ParamIn).bFlowCd == "TelebetB") ? "B" : _showType;
                        wShowType = _showType;
                        RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && q.wPlayType == wPlayType && q.wShowType == _showType && q.wCurrCode == _currCode).ToList();
                        wRollCombo = RollComboLst.FirstOrDefault().wRollCombo;

                        if (((Model.RollingModel)ParamIn).wTelbCashType == "CREDIT") {
                            wShareCreditAmount = ((Model.RollingModel)ParamIn).wAmount;
                        } else {
                            wCashAmount = ((Model.RollingModel)ParamIn).wAmount;
                        }
                    } else if (((Model.RollingModel)ParamIn).bFlowCd == "CustExtRoll") {
                        RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && (q.wPlayType == wPlayType || string.IsNullOrEmpty(q.wPlayType)) && q.wShowType == _showType && q.wCurrCode == _currCode).ToList();
                        wRollCombo = RollComboLst.FirstOrDefault().wRollCombo;
                        wCashAmount = ((Model.RollingModel)ParamIn).wAmount;

                    } else if (((Model.RollingModel)ParamIn).bFlowCd == "GroupMarker") {
                        _showType = "BG";
                        wShowType = "BG";
                        if (VisPlayType == Visibility.Visible)
                            wPlayType = "LIVE";
                        //RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && q.wPlayType == wPlayType && q.wShowType == _showType && q.wCurrCode == _currCode).ToList();
                        RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && (q.wPlayType == (string.IsNullOrEmpty(wPlayType) ? "" : wPlayType) || string.IsNullOrEmpty(q.wPlayType)) && q.wShowType == _showType).ToList();
                        wRollCombo = RollComboLst.FirstOrDefault().wRollCombo;
                    } else if (((Model.RollingModel)ParamIn).bFlowCd == "TelbGroupMarker") {
                        _showType = "BG";
                        wShowType = "BG";
                        if (VisPlayType == Visibility.Visible)
                            wPlayType = "LIVE";
                        //RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && q.wPlayType == wPlayType && q.wShowType == _showType && q.wCurrCode == _currCode).ToList();
                        RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && (q.wPlayType == (string.IsNullOrEmpty(wPlayType) ? "" : wPlayType) || string.IsNullOrEmpty(q.wPlayType)) && q.wShowType == _showType).ToList();
                        wRollCombo = RollComboLst.FirstOrDefault().wRollCombo;
                        wCashAmount = ((Model.RollingModel)ParamIn).wAmount;
                    } else if (((Model.RollingModel)ParamIn).bFlowCd == "PropsChip") {
                        if (((Model.RollingModel)ParamIn).wCardCode != null) {
                            UcAgentVM.wCardCode = ((Model.RollingModel)ParamIn).wCardCode;
                            UcAgentVM.wAgentCodeIn = ((Model.RollingModel)ParamIn).bAgentCodeIn;
                            UcAgentVM.wIsEnabled = false;
                        }
                        //2019-04-10  道具碼flow, showtype都設置為BE
                        _showType = "BE";
                        wShowType = _showType;
                        //if (((Model.RollingModel)ParamIn).wChipCode.Contains("EB") || ((Model.RollingModel)ParamIn).wChipCode.Contains("TB") || ((Model.RollingModel)ParamIn).wChipCode.Contains("EC") || ((Model.RollingModel)ParamIn).wChipCode.Contains("NEB")) {
                        //    _showType = "BE";
                        //    wShowType = _showType;
                        //} else if (LoginInfo.wCompNo == 51 && ((Model.RollingModel)ParamIn).wChipCode.Contains("HKDCNYB")) {
                        //    _showType = "BE";
                        //    wShowType = _showType;
                        //}

                        wPassShowTypeCheck = 'Y';

                        if (VisPlayType == Visibility.Visible)
                            wPlayType = "TEL";
                        RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && (q.wPlayType == (string.IsNullOrEmpty(wPlayType) ? "" : wPlayType) || string.IsNullOrEmpty(q.wPlayType)) && q.wShowType == _showType).ToList();
                        wRollCombo = ((Model.RollingModel)ParamIn).wChipCode + "|" + ((Model.RollingModel)ParamIn).wCurrCode;
                        wCashAmount = (((Model.RollingModel)ParamIn).wTranType == "CR") ? ((Model.RollingModel)ParamIn).wAmount : ((Model.RollingModel)ParamIn).wAmount * -1;
                    } else if (((Model.RollingModel)ParamIn).bFlowCd == "SCMv3_PropsChip") {
                        if (((Model.RollingModel)ParamIn).wCardCode != null) {
                            UcAgentVM.wCardCode = ((Model.RollingModel)ParamIn).wCardCode;
                            UcAgentVM.wAgentCodeIn = ((Model.RollingModel)ParamIn).bAgentCodeIn;
                            UcAgentVM.wIsEnabled = false;
                        }
                        //道具碼flow, showtype都設置為BE
                        _showType = "BE";
                        wShowType = _showType;

                        wPassShowTypeCheck = 'Y';

                        if (VisPlayType == Visibility.Visible)
                            wPlayType = "TEL";
                        RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && (q.wPlayType == (string.IsNullOrEmpty(wPlayType) ? "" : wPlayType) || string.IsNullOrEmpty(q.wPlayType)) && q.wShowType == _showType).ToList();
                        wRollCombo = ((Model.RollingModel)ParamIn).wChipCode + "|" + ((Model.RollingModel)ParamIn).wCurrCode;
                        wCashAmount = (((Model.RollingModel)ParamIn).wTranType == "CR") ? ((Model.RollingModel)ParamIn).wAmount : ((Model.RollingModel)ParamIn).wAmount * -1;
                    } else {
                        RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && (q.wPlayType == wPlayType || string.IsNullOrEmpty(q.wPlayType)) && q.wShowType == _showType).ToList();
                        wRollCombo = _chipCode + "|" + _currCode;

                        if (((Model.RollingModel)ParamIn).wCapitalType == "C" ||
                            ((Model.RollingModel)ParamIn).wCapitalType == "CC" ||
                            ((Model.RollingModel)ParamIn).wCapitalType == "CM") {
                            wCashAmount = ((Model.RollingModel)ParamIn).wAmount;
                            if (((Model.RollingModel)ParamIn).wCapitalType == "CM")
                                wIsMthInterestRoll = 'Y';
                        } else {
                            switch (((Model.RollingModel)ParamIn).wTranType) {
                                case "IO":
                                case "PO":
                                    wIOUAmount = ((Model.RollingModel)ParamIn).wAmount;
                                    break;
                                case "SO":
                                    wShareCreditAmount = ((Model.RollingModel)ParamIn).wAmount;
                                    break;
                                case "CIO":
                                    wCIOUAmount = ((Model.RollingModel)ParamIn).wAmount;
                                    break;
                            }

                            wIOURefNo = ((Model.RollingModel)ParamIn).wIOURefNo;
                        }
                    }
                    wTelbSessionID = ((Model.RollingModel)ParamIn).wTelebetSessionID;
                    wTelebetRid = ((Model.RollingModel)ParamIn).wTelebetRid;
                    wCustomerRID = ((Model.RollingModel)ParamIn).wCustomerRID;
                    wTelbType = ((Model.RollingModel)ParamIn).wTelbType;
                    wTelbCustomerID = ((Model.RollingModel)ParamIn).wTelbCustomerID;
                    wExtNo = ((Model.RollingModel)ParamIn).wExtNo;
                    wCreditType = ((Model.RollingModel)ParamIn).wCreditType;
                    __skipCheckAddCapital = true;
                    wSetType = true;

                } else if (ParamIn is TelebetRollingRequestModel) {

                    wTelbCustomerID = ((TelebetRollingRequestModel)ParamIn).wTelbCustomerID;
                    UcAgentVM.wCardCode = ((TelebetRollingRequestModel)ParamIn).wCardCode;
                    UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                    UcAgentVM.wIsEnabled = true;
                    UcCompanyCurrVM.wCurrCode = ((TelebetRollingRequestModel)ParamIn).wCurrCode;
                    wChipCode = ((TelebetRollingRequestModel)ParamIn).wChipCode.ToString().Substring(0, 3);
                    wAmount = ((TelebetRollingRequestModel)ParamIn).wAmount;
                    wSetType = false;

                    Set_CommandEnable(CommandLst.SearchCommand, false);
                    Set_CommandEnable(CommandLst.DelCommand, false);
                    Set_CommandEnable(CommandLst.ResetCommand, false);
                    Set_CommandEnable(CommandLst.SavePrintCommand, false);

                } else if (ParamIn is ModelBase) {
                    //PitRequestLst -> CounterRolling
                    if (((ModelBase)ParamIn).bFunctionCd == ViewModelCode.PITREQUESTLST) {
                        if (((ModelBase)ParamIn).bData is GetPitRequestDtlRp) {
                            GetPitRequestDtlRp _rp = (GetPitRequestDtlRp)((ModelBase)ParamIn).bData;
                            GetPitRequestDtlResult _result = _rp.wLst.FirstOrDefault();
                        }

                        TabControlSelectedIndex = 1;
                        //if (!String.IsNullOrEmpty(((ModelBase)ParamIn).bRefNo)) {
                        //    selectedRollTran = RollingTranData.Where(q => q.wTranNo == ((ModelBase)ParamIn).bRefNo).FirstOrDefault();
                        //}

                        //decimal _amt;
                        //if (decimal.TryParse(((ModelBase)ParamIn).bData.ToString(), out _amt)) {
                        //    wAmount = _amt;
                        //}
                    } else {
                        if (((ModelBase)ParamIn).bData is string) {
                            UcAgentVM.wCardCode = ((ModelBase)ParamIn).bData.ToString();
                            UcAgentVM.wAgentCodeIn = ((ModelBase)ParamIn).bAgentCodeIn;
                        }

                        ParamIn = new ModelBase();

                        if (!String.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                            SearchByRollingTranData();

                            UcAgentRollingInfoVM.wCardCode = UcAgentVM.wCardCode;
                            UcAgentRollingInfoVM.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                        }
                    }
                }

            } finally {
                IsBusy = false;
            }
        }


        private async void GetRollTranDtlListData(string pTranNo) {
            __pTranNo = pTranNo;
            if (!IsFlow) {
                IsDtlBusy = true;
            }

            try {
                if (!string.IsNullOrEmpty(pTranNo)) {
                    GetRollingTranDtlByTranNoRt _rt = new GetRollingTranDtlByTranNoRt() {
                        pTranNo = pTranNo
                    };
                    GetRollingTranDtlByTranNoRp _u = await __repository.GetRollingTranDtlByTranNo(_rt);

                    if (_u.wRecordCount > 0 && _u.msg == "OK") {
                        Set_RollTranListData(new ObservableCollection<GetRollTranDtlByTranNoResult>(_u.wLst));
                    } else {
                        //_UcPagerVM.RecordCount = 0;
                        if (RollingTranDtlData != null) {
                            RollingTranDtlData = new ObservableCollection<GetRollTranDtlByTranNoResult>();
                            __pTranNo = string.Empty;
                        }
                    }
                }
            } finally {
                IsDtlBusy = false;
            }
        }



        private async void Set_RollTranListData(ObservableCollection<GetRollTranDtlByTranNoResult> wLst) {
            RollingTranDtlData = wLst;
            wIsLocalCapital = wLst.OrderBy(q => q.wSeqNo).FirstOrDefault().wIsLocalCapital;
        }

        private async void GetIOUTranForRollingRefData(int pCompNo, string pAgentCodeIn, string pCardCode, string pCurrCode) {
            GetIOUTranForRollingRefRt _rt = new GetIOUTranForRollingRefRt() {
                pCompNo = pCompNo,
                pAgentCodeIn = pAgentCodeIn,
                pCardCode = pCardCode,
                pCurrCode = pCurrCode
            };
            GetIOUTranForRollingRefRp _u = await __repository.GetIOUTranForRollingRef(_rt);
            if (_u.wRecordCount > 0) {
                IOUTranForRollingRefLst = new ObservableCollection<GetIOUTranForRollingRefResult>(_u.wLst);

                if (ParamIn is Model.RollingModel && !string.IsNullOrEmpty(wIOURefNo)) {
                    var _selected = IOUTranForRollingRefLst.Where(q => q.wRefNo == wIOURefNo);
                    if (_selected.Any()) {
                        IOURecordSelected = _selected.FirstOrDefault();
                    }
                }
            } else {
                if (IOUTranForRollingRefLst != null && IOUTranForRollingRefLst.Count > 0) {
                    Application.Current.Dispatcher.Invoke(DispatcherPriority.Normal,
                        (ThreadStart)delegate () {
                            IOUTranForRollingRefLst.Clear();
                        }
                    );
                }
            }
        }

        private void SelectedCapitalData(GetCounterRollingRollTranResult pRecord) {
            CreatePopup(typeof(RollingCapitalLstView), "", new RollingTranModel() { wTranNo = pRecord.wTranNo, wBatchGuid = pRecord.wBatchGuid }, true);
        }

        private void RefData(GetCounterRollingRollTranResult pRecord) {
            CreatePopup(typeof(RollingEditRefNoView), "", new RollingTranModel() {
                wAgentCodeIn = pRecord.wAgentCodeIn,
                wTranNo = pRecord.wTranNo,
                wAgentCardCodeDisplay = pRecord.wAgentCardCodeDisplay,
                wAgentCode = pRecord.wAgentCode,
                wCardCode = pRecord.wCardCode,
                wOperateRefNo = pRecord.wOperateRefNo,
                wForeignRefNo = pRecord.wForeignRefNo,
                wBPlayRefNo = pRecord.wBPlayRefNo,


                wCanEditTableCheckOut = false,
                wRollingKey = pRecord.wRollingKey ?? 0,
                wTableCheckOutAmt = pRecord.wTableCheckOutAmt ?? 0,
                wTips = pRecord.wTips ?? 0,
                wWinLoss = pRecord.wWinLoss ?? 0,

            }, true);
        }

        private void OutSideData(GetCounterRollingRollTranResult pRecord) {
            string pRtnToken = "CounterRollOutSide";
            if ((pRecord.wTelbSessionID ?? -1) != -1) {
                GetMCustomerTelbLogBySessionIDRp _rp = new GetMCustomerTelbLogBySessionIDRp();
                _rp = __repository.GetMCustomerTelbLogBySessionID(
                            new GetMCustomerTelbLogBySessionIDRt {
                                pSessionID = pRecord.wTelbSessionID ?? -1,
                                pRollTranRid = pRecord.RowID ?? 0
                            }
                );
                if (_rp.wLst.Select(s => s.wRollingStatus).FirstOrDefault() == '2') {
                    CreatePopup(typeof(CounterRollOutSideView), pRtnToken, new RollingTranModel() {
                        wAgentCodeIn = pRecord.wAgentCodeIn,
                        wTranNo = pRecord.wTranNo,
                        wAgentCardCodeDisplay = pRecord.wAgentCardCodeDisplay,
                        wAgentCode_Display = pRecord.wAgentCode_Display,
                        wAgentCode = pRecord.wAgentCode,
                        wRollingKey = pRecord.wRollingKey ?? 0,
                        wCurrCode = pRecord.wCurrCode,
                        wCName = pRecord.wCName,
                        wShowType = pRecord.wShowType
                    }, true);
                } else {
                    ShowMessage(DialogType.Information, Lang.msgSCMCustExitYet);
                }
            } else {
                CreatePopup(typeof(CounterRollOutSideView), pRtnToken, new RollingTranModel() {
                    wAgentCodeIn = pRecord.wAgentCodeIn,
                    wTranNo = pRecord.wTranNo,
                    wAgentCardCodeDisplay = pRecord.wAgentCardCodeDisplay,
                    wAgentCode_Display = pRecord.wAgentCode_Display,
                    wAgentCode = pRecord.wAgentCode,
                    wRollingKey = pRecord.wRollingKey ?? 0,
                    wCurrCode = pRecord.wCurrCode,
                    wCName = pRecord.wCName,
                    wShowType = pRecord.wShowType
                }, true);
            }


        }

        private async void LoadAgentExt(string AgentCodeIn) {
            try {
                IsBusy = true;
                GetAgentExtByAgentCodeInRt _rt = new GetAgentExtByAgentCodeInRt() {
                    pAgentCodeIn = AgentCodeIn
                };
                GetAgentExtByAgentCodeInRp _rp = await __repository.GetAgentExtByAgentCodeInAsync(_rt);

                if (_rp.msg == "OK") {
                    if (_rp.wLst.Any()) {
                        AgentExtResult = _rp.wLst.FirstOrDefault();

                        //UcNationVM.StartAddressList = new AddressList {
                        //    CountryCode = UcAgentVM.AgentData.wNationality,
                        //    ProvinceCode = AgentExtResult.wProvinceCode,
                        //    CountyCode = AgentExtResult.wCountyCode,
                        //    CityCode = AgentExtResult.wCityCode

                        //};

                        _ProvinceCode_Org = AgentExtResult.wProvinceCode;
                        _CountyCode_Org = AgentExtResult.wCountyCode;
                        _CityCode_Org = AgentExtResult.wCityCode;

                        //if (UcAgentVM.AgentData.wNationality == "CHN") { UcNationVM.VisDetail = Visibility.Visible; } else { UcNationVM.VisDetail = Visibility.Collapsed; }

                        UcNationVM.LoadNationData(UcAgentVM.AgentData.wNationality, AgentExtResult.wProvinceCode, AgentExtResult.wCityCode, AgentExtResult.wCountyCode);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == ViewModelCode.ROLLINGEDITREFNO.ToString() && pRtnType == PopupResultType.Success) {
                LoadData();
            }

            if (pFunctionCd == ViewModelCode.COUNTERROLLINGCONFIRM && pRtnType == PopupResultType.Success) {
                __ConfirmSave = true;
            }

            if (pFunctionCd == "Pop_Dialog_Message") {
                if (pRtnType == PopupResultType.Success) {
                    __continueSave = true;
                } else {
                    __continueSave = false;
                }
            }

            if (pFunctionCd == ViewModelCode.TRANSFERCENTRE && pRtnType == PopupResultType.Success) {
                __UpdateAuthRid = ((TransferCentreModel)pRtn).pTM.wAuthBy;
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadData();
                    break;
            }
        }

        public override bool Before_SavePrintCommand() {
            return (Before_SaveCommand() && Before_PrintCommand() && base.Before_SavePrintCommand());
        }

        public override bool Before_SaveCommand() {
            __isSaveRolling = true;
            //LogFatal("\r\n" + LoginInfo.wLoginGuid + "    " + DateTime.UtcNow.AddHours(8) + " Before_SaveCommand" + UcAgentVM.wAgentCode + UcAgentVM.wCardCode);
            List<GetCounterRollingRollTranResult> _data;

            if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                _data = RollingTranData.Where(q => q.wAgentCardCodeDisplay == string.Format("{0}{1}", UcAgentVM.wAgentCode_DisPlay, UcAgentVM.wCardCode)).ToList();
                if (_data.Any()) {

                    if ((_data.FirstOrDefault().wTelbSessionID ?? -1) != -1 && _data.FirstOrDefault().wShowType == "KEY") {
                        ShowMessage(DialogType.Error, Lang.txtTelbRecordCannotAddCapital);
                        __isSaveRolling = false;
                        return false;
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.txtMsgInfoAgentRequired);
                __isSaveRolling = false;
                return false;
            }

            if (string.IsNullOrEmpty(wRollCombo)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.txtRollChipOpt + ")");
                __isSaveRolling = false;
                return false;
            }

            if (string.IsNullOrEmpty(wSettleCurrCode) && VisSettleCurrCode == Visibility.Visible) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.txtSettleCurrCode + ")");
                __isSaveRolling = false;
                return false;
            }

            if (LoginInfo.wNotForRolling == "Y") {
                ShowMessage(DialogType.Error, Lang.msgNotAllowToUseThisFunction);
                __isSaveRolling = false;
                return false;
            }
            if (wIsMthInterestRoll == 'Y' && wIsLocalCapital == 'Y') {
                ShowMessage(DialogType.Error, Lang.msgNotAllowToSelectBoth + ":" + Lang.wIsMthInterestRoll + "," + Lang.wIsLocalCapital);
                __isSaveRolling = false;
                return false;
            }
            if ((wSetType && (wCashAmount ?? 0) == 0 && (wShareCreditAmount ?? 0) == 0 && (wCIOUAmount ?? 0) == 0 && (wIOUAmount ?? 0) == 0 && (wMTHINTAmount ?? 0) == 0)
                || ((wAmount ?? 0) == 0 && !wSetType)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.txtNoRolling + ")");
                __isSaveRolling = false;
                return false;
            }
            if (VisPlayType == Visibility.Visible && wPlayType == null) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.txtBettingMethod + ")");
                __isSaveRolling = false;
                return false;
            }
            if (((wShareCreditAmount ?? 0) != 0 || (wIOUAmount ?? 0) != 0 || (wCIOUAmount ?? 0) != 0 || ((wCashAmount ?? 0) != 0 && wIsMthInterestRoll == 'Y') || (wMTHINTAmount ?? 0) != 0)
                 && string.IsNullOrEmpty(wIOURefNo)) {
                if (MessageBox.Show(Lang.msgMissingIOURefNo, Lang.msgAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.Cancel) {
                    __isSaveRolling = false;
                    return false;
                }
            }
            if (ParamIn is Model.RollingModel) {
                GetCounterRollingRollTranResult _pRecord = RollingTranData.Where(w => w.wAgentCodeIn == UcAgentVM.wAgentCodeIn && w.wCardCode == UcAgentVM.wCardCode).FirstOrDefault();
                if (_pRecord != null) {
                    GetCustomerTelebetLog_RollingRt _rt = new GetCustomerTelebetLog_RollingRt() { pRollTranID = _pRecord.RowID };
                    GetCustomerTelebetLog_RollingRp _u = __repository.GetCustomerTelebetLog_Rolling(_rt);
                    if (_u.wLst.Where(w => w.wSessionID != wTelbSessionID).Any()) {
                        ShowMessage(DialogType.Error, Lang.global_msgRollTranRIDUsed + _u.wLst.Where(w => w.wSessionID != wTelbSessionID).FirstOrDefault().wCustomerID);
                        __isSaveRolling = false;
                        return false;
                    }
                }

                if (((Model.RollingModel)ParamIn).bFlowCd == "TelebetB" && string.IsNullOrEmpty(wBPlayRefNo)) {
                    ShowMessage(DialogType.Error, Lang.txtMsgInfoBPlayRefNoRequired);
                    __isSaveRolling = false;
                    return false;
                }
                if (UcCompanyCurrVM.wCurrCode != null) {
                    if ((((Model.RollingModel)ParamIn).bFlowCd == "Telebet" || ((Model.RollingModel)ParamIn).bFlowCd == "TelebetB" || ((Model.RollingModel)ParamIn).bFlowCd == "CustExtRoll")
                        && ((Model.RollingModel)ParamIn).wCurrCode != UcCompanyCurrVM.wCurrCode) {
                        ShowMessage(DialogType.Error, Lang.msgCustCurrCodeMismatch);
                        __isSaveRolling = false;
                        return false;
                    }
                }
            }


            if (IsRollingDailyAmtNegative() || IsRollingAmtNegative()) {
                ShowDialogMessage(Lang.global_msgNegativeAmtAfterRolling, DialogType.WarningConfirm);

                if (!__continueSave) {
                    __continueSave = true;
                    __isSaveRolling = false;
                    return false;
                }
            }


            if (IsSysEnableNationVM && IsEnableNationVM) {
                string _provinceCode = UcNationVM.EnteredProvince == null ? "" : UcNationVM.EnteredProvince.wCountryCode ?? "";
                long wSessionID = _data.Count() > 0 ? (_data.FirstOrDefault().wTelbSessionID ?? -1) : -1;
                if (_provinceCode == "" && // 無入
                    UcAgentVM.AgentData.wNationality == "CHN" && // 要係中國先check
                    wOperateRefNo == "" && // 唔係營運數
                    wForeignRefNo == "" && // 唔係海外數
                    wSessionID == -1 && // 唔係電投數
                    wIsSkipNation == "N"
                    ) {
                    ShowMessage(DialogType.Error, Lang.txtMissingNationErrMsg);
                    __isSaveRolling = false;
                    return false;
                }
            }

            ////OP#24155，出碼時，符合設定需要提示,2019-01-04
            //if (IsApproveRolling) {
            //    if (MessageBox.Show(Lang.msgApproveRolling, "", MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
            //        __isSaveRolling = false;
            //        return false;
            //    }
            //}

            //OP#30229 R#59372 20190617 帪房出碼電話通知 保存符合設定彈出確認框（判斷條件還沒確定）
            if ((IsCashInRolling == true && (wIsMthInterestRoll == 'Y' || wIsLocalCapital == 'Y' || (wCashAmount ?? 0) != decimal.Zero))
                || (IsBeforeMarkerNotify && ParamIn.bFlowCd == "BPlay")  //2019-06-25 B數流程轉碼時根據個人化設定顯示提示
                || (IsBeforeMarkerNotify && !IsFlow)          //2019-06-25 賬房轉碼時根據個人化設定顯示提示
                ) {
                if (MessageBox.Show(Lang.msgAskConfirmTelInformUpLvl, "", MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    __isSaveRolling = false;
                    return false;
                }
            }

            __isSaveRolling = true;
            //LogFatal("\r\n" + LoginInfo.wLoginGuid + "    " + DateTime.UtcNow.AddHours(8) + " Before_SaveCommand __isSaveRolling" + UcAgentVM.wAgentCode + UcAgentVM.wCardCode);

            LogFatal(
            "\r\n" +
            string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
            string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
            string.Concat("\r\n Process : ", " Before_SaveCommand __isSaveRolling") +
            string.Concat("\r\n Log Guid : ", __Guid) +
            string.Concat("\r\n Log Agent : ", UcAgentVM.wAgentCode, " ", UcAgentVM.wCardCode) +
            string.Concat("\r\n Log Key : ", wSetType) +

            string.Concat("\r\n Log CurrCode : ", _UcCompanyCurrVM.wCurrCode) +
            string.Concat("\r\n Log ChipCode : ", wChipCode) +

            string.Concat("\r\n Log wAmount : ", wAmount) +
            string.Concat("\r\n Log wCashAmount : ", wCashAmount) +
            string.Concat("\r\n Log wShareCreditAmount : ", wShareCreditAmount) +
            string.Concat("\r\n Log wCIOUAmount : ", wCIOUAmount) +
            string.Concat("\r\n Log wIOUAmount : ", wIOUAmount) +
            string.Concat("\r\n Log wMTHINTAmount : ", wMTHINTAmount) +
            string.Concat("\r\n Log wNationality : ", UcAgentVM.AgentData.wNationality) +
            string.Concat("\r\n Log wProvinceCode : ", UcNationVM.EnteredProvince == null ? "" : UcNationVM.EnteredProvince.wCountryCode ?? "") +
            string.Concat("\r\n Log wIsSkipNation : ", wIsSkipNation) +
            "\r\n"
            );

            return base.Before_SaveCommand();
        }

        private bool IsRollingAmtNegative() {
            var _rolling = (wSetType) ? ((wCashAmount ?? 0) + (wShareCreditAmount ?? 0) + (wIOUAmount ?? 0) + (wCIOUAmount ?? 0) + (wMTHINTAmount ?? 0)) : (wAmount ?? 0);
            var _wCurrCode = _UcCompanyCurrVM.wCurrCode;

            var _r = UcAgentRollingInfoVM.AgentRollingInfoDataByCurrCode.FirstOrDefault(m => m.wCurrCode == _wCurrCode);
            var _wRollCageMonthlyAmt = _r == null ? 0 : _r.wRollCageMonthlyAmt;

            if (_rolling + _wRollCageMonthlyAmt < 0) {
                return true;
            }

            return false;
        }

        private bool IsRollingDailyAmtNegative() {
            var _rolling = (wSetType) ? ((wCashAmount ?? 0) + (wShareCreditAmount ?? 0) + (wIOUAmount ?? 0) + (wCIOUAmount ?? 0) + (wMTHINTAmount ?? 0)) : (wAmount ?? 0);
            var _wCurrCode = _UcCompanyCurrVM.wCurrCode;

            var _r = UcAgentRollingInfoVM.AgentRollingInfoDataByCurrCode.FirstOrDefault(m => m.wCurrCode == _wCurrCode);
            var _wRollCageDailyAmt = _r == null ? 0 : _r.wRollCageDailyAmt;

            if (_rolling + _wRollCageDailyAmt < 0) {
                return true;
            }

            return false;
        }

        private async void SaveData() {

            try {
                IsBusy = true;

                //2018-09-04 OP#20576,會計開戶條件，開戶條件不達標，不可以轉碼
                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SPECIALCREATEACCT", "") == "Y") {
                    //這裡只能選擇同步，因為如果用異步的話，會提前set IOURecordSelected = null;數據會不正確
                    GetAgentIsCreateQualifiedRp _rp = __repository.GetAgentIsCreateQualified(new GetAgentIsCreateQualifiedRt {
                        pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        pCheckType = "ROLLING",
                        pCashChipXML = null

                    });

                    if (_rp.msg == "OK") {
                        if (_rp.wResult != null && _rp.wResult.wIsQualified == "N" && _rp.wResult.wIsShowRemindMessage == "Y") {
                            ShowMessage(DialogType.Error, Lang.global_msgAgentCreateUnqualifiedCannotRolling);
                            return;
                        }
                    } else {
                        ShowMessage(DialogType.Error, _rp.msg);
                        return;
                    }
                }

                string _currCode = "";
                string _chipCode = "";
                string _saveShowType = wShowType;


                _currCode = _UcCompanyCurrVM.wCurrCode;
                _chipCode = wChipCode;

                __pRecord = RollingTranData.Where(w => w.wAgentCodeIn == UcAgentVM.wAgentCodeIn && w.wCardCode == UcAgentVM.wCardCode).FirstOrDefault();
                if (__pRecord != null) {
                    _currCode = __pRecord.wCurrCode;
                    _chipCode = __pRecord.wChipCode;
                }
                //LogFatal("\r\n" + LoginInfo.wLoginGuid + "    " + DateTime.UtcNow.AddHours(8) + " SaveData Set Rolling " + UcAgentVM.wAgentCode + UcAgentVM.wCardCode);

                decimal _ttlRolling = 0;

                if (RollingTranDtlData != null) {
                    _ttlRolling = RollingTranDtlData.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).Sum(s => s.wRolling);
                }

                //2019-03-28 OP#26437 優化2,3道具碼修改 卡卡灣 帳房轉碼 電投碼/新好E投碼 生成的轉碼數 都要入電投櫃數表
                if (LoginInfo.wCompNo == 30 && (_chipCode == "TB" || _chipCode == "NEB")) {
                    if (!string.IsNullOrEmpty(wBPlayRefNo)) {
                        _saveShowType = "BE";
                    } else {
                        _saveShowType = "E";
                    }
                    wPassShowTypeCheck = 'Y';
                }

                //2019-04-10  道具碼flow, showtype都設置為BE
                if (ParamIn?.bFlowCd == "PropsChip") {
                    _saveShowType = "BE";
                    wPassShowTypeCheck = 'Y';
                }

                if (ParamIn?.bFlowCd == "SCMv3_PropsChip") {
                    _saveShowType = "BE";
                    wPassShowTypeCheck = 'Y';
                }

                GetRollTranDtlByTranNoResult _RollTranDtl = new GetRollTranDtlByTranNoResult() {
                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    wAgentCode = UcAgentVM.AgentData.wAgentCode,
                    wLineGrp = UcAgentVM.AgentData.wLineGrp,
                    wCName = UcAgentVM.wAgentCName,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCageCName = LoginInfo.wCageCName,
                    wCompNo = LoginInfo.wCompNo,
                    wCardCode = string.IsNullOrEmpty(UcAgentVM.wCardCode) ? string.Empty : UcAgentVM.wCardCode,
                    wCashType = "N",
                    wDate = LoginInfo.wInputDate,
                    wShift = Convert.ToChar(LoginInfo.wInputShift),
                    wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                    wCounter = LoginInfo.wCounter,
                    wCurrCode = _currCode,
                    wChipCode = _chipCode,
                    wRolling = (wSetType) ? ((wCashAmount ?? 0) + (wShareCreditAmount ?? 0) + (wIOUAmount ?? 0) + (wCIOUAmount ?? 0) + (wMTHINTAmount ?? 0)) : (wAmount ?? 0),
                    wCashAmt = wCashAmount ?? 0,
                    wCapitalAmt = wShareCreditAmount ?? 0,
                    wIOUAmt = wIOUAmount ?? 0,
                    wCIOUAmt = wCIOUAmount ?? 0,
                    wMIOUAmt = wMTHINTAmount ?? 0,
                    wIsMthInterestRoll = wCashAmount > 0 ? wIsMthInterestRoll : 'N',
                    wIsLocalCapital = wCashAmount > 0 ? wIsLocalCapital : 'N',
                    wSetType = (wSetType) ? "KEY" : "NORM",
                    wIOURefNo = wIOURefNo ?? "",
                    wRemark = wRemark ?? "",
                    wTranNo = "0",
                    wPrtPage = nuPrtPage,
                    wPrtRow = nuPrtRow,
                    wSeqNo = 1,
                    wDailyBal = 0,
                    wMthBal = 0,
                    wAgentStaffName = agentStaffName ?? "",
                    wRollDateTime = DateTime.UtcNow.AddHours(8),
                    wRefNoOperate = wOperateRefNo == null ? "" : wOperateRefNo.ToUpper(),
                    wRefNoForeign = wForeignRefNo == null ? "" : wForeignRefNo.ToUpper(),
                    wRefNoBPlay = wBPlayRefNo == null ? "" : wBPlayRefNo.ToUpper(),
                    wSettleInstantTranNo = "",
                    wPlayType = wPlayType == null ? "" : wPlayType,
                    wCustType = wCashAmount > 0 ? Convert.ToChar(wIsCustType) : 'N',
                    wTelbSessionID = wTelbSessionID,
                    wUpdBy = _CageUpdateBy ?? 0,
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wAuthBy = base.UpdateAuthRid ?? 0,
                    wRollSource = wRollSource ?? "",
                    wGuid = __Guid,
                    wShowType = _saveShowType,
                    wPassShowTypeCheck = wPassShowTypeCheck,
                    wRollTranRolling = _ttlRolling + ((wSetType) ? ((wCashAmount ?? 0) + (wShareCreditAmount ?? 0) + (wIOUAmount ?? 0) + (wCIOUAmount ?? 0) + (wMTHINTAmount ?? 0)) : (wAmount ?? 0)),
                    wIsSkipNation = Convert.ToChar(wIsSkipNation),
                    wSettleCurrCode = VisSettleCurrCode == Visibility.Visible ? wSettleCurrCode == null ? "" : wSettleCurrCode : _currCode,
                    wPlaceUpdBy = _PlaceUpdateBy ?? 0
                };

                LogFatal(
                "\r\n" +
                string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                string.Concat("\r\n User id : ", _CageUpdateBy) +
                string.Concat("\r\n Process : ", "  SaveData Set Rolling ") +
                string.Concat("\r\n Log Guid : ", __Guid) +
                string.Concat("\r\n Log Agent : ", _RollTranDtl.wAgentCodeIn + " " + _RollTranDtl.wAgentCode + " " + _RollTranDtl.wCardCode) +
                string.Concat("\r\n Log Agent Name : ", _RollTranDtl.wCName) +

                string.Concat("\r\n Log CurrCode : ", _RollTranDtl.wCurrCode) +
                string.Concat("\r\n Log ChipCode : ", _RollTranDtl.wChipCode) +
                string.Concat("\r\n Log wRolling : ", _RollTranDtl.wRolling) +

                string.Concat("\r\n Log Key : ", _RollTranDtl.wSetType) +
                string.Concat("\r\n Log wAmount : ", wAmount) +
                string.Concat("\r\n Log wCashAmount : ", wCashAmount) +
                string.Concat("\r\n Log wShareCreditAmount : ", wShareCreditAmount) +
                string.Concat("\r\n Log wCIOUAmount : ", wCIOUAmount) +
                string.Concat("\r\n Log wIOUAmount : ", wIOUAmount) +
                string.Concat("\r\n Log wMTHINTAmount : ", wMTHINTAmount) +
                string.Concat("\r\n Log wNationality : ", UcAgentVM.AgentData.wNationality) +
                string.Concat("\r\n Log wProvinceCode : ", UcNationVM.EnteredProvince == null ? "" : UcNationVM.EnteredProvince.wCountryCode ?? "") +
                string.Concat("\r\n Log wIsSkipNation : ", wIsSkipNation) +
                "\r\n"
                );

                NationModel _nationModel = new NationModel();
                if (IsSysEnableNationVM &&
                    UcAgentVM.AgentData.wIsOtherLineGrp != 'Y' &&
                            (
                                _ProvinceCode_Org != (UcNationVM.EnteredProvince.wCountryCode ?? "") ||
                                _CountyCode_Org != (UcNationVM.EnteredCounty.wCountryCode ?? "") ||
                                _CityCode_Org != (UcNationVM.EnteredCity.wCountryCode ?? "")
                            ) || wIsSkipNation == "Y") {

                    string _action = "";
                    bool _isNew = false;

                    if (_ProvinceCode_Org == "" && _CountyCode_Org == "" && _CityCode_Org == "")
                        _isNew = true;


                    if (UcNationVM.EnteredProvince != null) {
                        _nationModel.wProvinceCode = UcNationVM.EnteredProvince.wCountryCode;
                        _action = _isNew ? "I" : _ProvinceCode_Org != UcNationVM.EnteredProvince.wCountryCode ? "U" : "";
                    }

                    if (UcNationVM.EnteredCounty != null) {
                        _nationModel.wCountyCode = UcNationVM.EnteredCounty.wCountryCode;
                        _action = _isNew ? "I" : _CountyCode_Org != UcNationVM.EnteredCounty.wCountryCode ? "U" : "";
                    }
                    if (UcNationVM.EnteredCity != null) {
                        _nationModel.wCityCode = UcNationVM.EnteredCity.wCountryCode;
                        _action = _isNew ? "I" : _CityCode_Org != UcNationVM.EnteredCity.wCountryCode ? "U" : "";
                    }

                    if (wIsSkipNation == "Y")
                        _action = "S";

                    _nationModel.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                    _nationModel.wUpdBy = _CageUpdateBy ?? 0;
                    _nationModel.wUpdDt = DateTime.UtcNow.AddHours(8);
                    _nationModel.wAuthBy = base.UpdateAuthRid ?? 0;
                    _nationModel.wActionType = _action;
                    _nationModel.wNationality = UcAgentVM.AgentData.wNationality;
                }



                CreatePopup(typeof(View.Popup.PopupRollingConfirmView), ViewModelCode.COUNTERROLLINGCONFIRM, new Model.RollingConfirmModel() {
                    wRollingCard = _RollTranDtl.wAgentCode + _RollTranDtl.wCardCode,
                    wCName = _RollTranDtl.wCName,
                    wCurrCode = _RollTranDtl.wCurrCode,
                    wRolling = _RollTranDtl.wRolling,
                    wRemark = _RollTranDtl.wRemark,
                    wIsKey = _RollTranDtl.wSetType == "KEY"
                });

                if (__ConfirmSave) {

                    //send message
                    if (LoginInfo.wIsCounter) {
                        Func.SendMoniterMessage(new DualMonDataModel() {
                            wAgentCode = _RollTranDtl.wAgentCode + _RollTranDtl.wCardCode,
                            wAgentCName = _RollTranDtl.wCName,
                            wType = "ROLLING",
                            wCurDateTime = _RollTranDtl.wRollDateTime,
                            wAmount = _RollTranDtl.wRolling,
                            wChipCode = _RollTranDtl.wChipCode,
                            wCurrCode = _RollTranDtl.wCurrCode,
                            wTotalAmount = _RollTranDtl.wRollTranRolling
                        });

                        PostIPad3Bo(IPAD3BOType.Post_Rolling, new Ipad3Bo_PostAgentRollingActionModel() {
                            pdevice = LoginInfo.wDevice,
                            ptoken = "",
                            wAccountType = UcAgentVM.AgentData.wAccountType,
                            wAgentCodeIn = _RollTranDtl.wAgentCodeIn,
                            wAgentCode = _RollTranDtl.wAgentCode + _RollTranDtl.wCardCode,
                            wCName = _RollTranDtl.wCName,
                            wLanguage = UcAgentVM.AgentData.wLang1,
                            pAgentType_AP = "A",
                            wCurrCode = _RollTranDtl.wCurrCode,
                            wRolling = _RollTranDtl.wRolling,
                            wTtlRolling = _RollTranDtl.wRollTranRolling ?? 0

                        });
                    }

                    List<GetRollTranDtlByTranNoResult> RollTranDtlLst = new List<GetRollTranDtlByTranNoResult>() { _RollTranDtl };
                    ERollTranRecordInsertXMLRt rt = new ERollTranRecordInsertXMLRt() { pData = RollTranDtlLst.ToArray(), pCompNo = LoginInfo.wCompNo, bUserLineGrp = UcAgentVM.AgentData.wLineGrp, pNationModel = _nationModel };
                    //LogFatal("\r\n" + LoginInfo.wLoginGuid + "    " + DateTime.UtcNow.AddHours(8) + " SaveData ERollTranRecordInsertXML " + UcAgentVM.wAgentCode + UcAgentVM.wCardCode);

                    LogFatal(
                    "\r\n" +
                    string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                    string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                    string.Concat("\r\n User id : ", _CageUpdateBy) +
                    string.Concat("\r\n Process : ", "  SaveData ERollTranRecordInsertXML ") +
                    string.Concat("\r\n Log Guid : ", __Guid) +
                    string.Concat("\r\n Log Agent : ", _RollTranDtl.wAgentCodeIn + " " + _RollTranDtl.wAgentCode + " " + _RollTranDtl.wCardCode) +
                    string.Concat("\r\n Log Agent Name : ", _RollTranDtl.wCName) +

                    string.Concat("\r\n Log CurrCode : ", _RollTranDtl.wCurrCode) +
                    string.Concat("\r\n Log ChipCode : ", _RollTranDtl.wChipCode) +
                    string.Concat("\r\n Log wRolling : ", _RollTranDtl.wRolling) +

                    string.Concat("\r\n Log Key : ", _RollTranDtl.wSetType) +
                    string.Concat("\r\n Log wAmount : ", wAmount) +
                    string.Concat("\r\n Log wCashAmount : ", wCashAmount) +
                    string.Concat("\r\n Log wShareCreditAmount : ", wShareCreditAmount) +
                    string.Concat("\r\n Log wCIOUAmount : ", wCIOUAmount) +
                    string.Concat("\r\n Log wIOUAmount : ", wIOUAmount) +
                    string.Concat("\r\n Log wMTHINTAmount : ", wMTHINTAmount) +
                    string.Concat("\r\n Log wNationality : ", _nationModel.wNationality) +
                    string.Concat("\r\n Log wProvinceCode : ", _nationModel.wProvinceCode) +
                    string.Concat("\r\n Log wIsSkipNation : ", _RollTranDtl.wIsSkipNation) +
                    "\r\n"
                    );

                    #region normal save
                    ERollTranRecordInsertXMLRp _rtn = await __repository.ERollTranRecordInsertXML(rt);

                    if (_rtn.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        GetRollingCashResult _rollingCash = new GetRollingCashResult();
                        GetRollingCashRt _GetRollingCashRt = new GetRollingCashRt() { pRollTranDtlRID = (long)_rtn.wRollTranDtlRID };
                        GetRollingCashRp _GetRollingCashRp = __repository.GetRollingCash(_GetRollingCashRt);
                        if (_GetRollingCashRp.wLst != null && _GetRollingCashRp.wLst.Count() > 0) {
                            _rollingCash = _GetRollingCashRp.wLst.FirstOrDefault();
                            _RollTranDtl.wCageDailyBal = _rollingCash.wCageDailyBal ?? 0;
                            _RollTranDtl.wRollTranRolling = _rollingCash.wRollTranBal ?? 0;
                        }
                        if ((wIsMthInterestRoll != 'Y' && (_rollingCash.wRollingCashAmt ?? 0) != 0) || ((_rollingCash.wRollingCashRtnAmt ?? 0) != 0))
                            SendSMS((long)_rtn.wRollTranDtlRID);
                        if (__isSavePrintSlip) {
                            SetSlip(_RollTranDtl);
                            //if (!string.IsNullOrEmpty(_rollingCash.wBPlayRefNo))
                            //    SetBPlaySlip(RollTranDtl, _rollingCash.wBPlayRefNo, _rollingCash.wBPlayAgentPortionStr, _rollingCash.wCapital ?? 0, _rollingCash.wCapLimitAmt ?? 0);
                            __isSavePrintSlip = false;
                        }

                        if (IsNationVMVisibility == Visibility.Visible && UcAgentVM.AgentData.wAgentCodeIn == AgentExtResult.wAgentCodeIn) {
                            SendSMSAgentType();
                        }

                        SetAgentFollowForMDClientRp _afrp = await __repository.SetAgentFollowForMDClientAsync(new SetAgentFollowForMDClientRt() {
                            pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            pUpdBy = _CageUpdateBy ?? 0
                        });

                        if (_afrp.msg == "OK" && _afrp.wLst.Count() > 0) {
                            SendFirstRollFollowSMS(_afrp.wLst.FirstOrDefault());

                            var _ADAccount = new Dictionary<long, string>();
                            _ADAccount.Add(_afrp.wLst.FirstOrDefault().wUsrRid ?? 0, _afrp.wLst.Select(s => s.wADAccount).FirstOrDefault() ?? "");

                            SendAgentFollowUpdSMS(new SMSAgentFollowUpdModel() {
                                wAgentCodeIn = _afrp.wLst.Select(s => s.wAgentCodeIn).FirstOrDefault() ?? "",
                                wType = Lang.txtSMSAGENTFOLLOWUPD_NEW,
                                wDateTime = DateTime.UtcNow.AddHours(8),
                                wCompNo = LoginInfo.wCompNo,
                                wAgentFollow = string.Format("{0}", "<wtxtMDFollow>：" + _afrp.wLst.Select(s => s.wTeamName).FirstOrDefault() ?? "" + "-" + _afrp.wLst.Select(s => s.wUsrCName).FirstOrDefault() ?? ""),
                                wADAccounts = _ADAccount
                            });

                            if (!string.IsNullOrEmpty(_afrp.wLst.Select(s => s.wAgentCodeIn).FirstOrDefault())) {//2018-03-23 R#45990,R#16177,Feature 新開戶及新會籍SMS 介紹助理部分
                                SendIntroduceFollowStaffSMS(_afrp.wLst.Select(s => s.wAgentCodeIn).FirstOrDefault());
                            }
                        }

                        LoadData(true);


                        if (_RollTranDtl.wTelbSessionID != null && _RollTranDtl.wSetType == "KEY") {
                            //long? _SessionID = (_RollTranDtl.wTelbSessionID ?? -1);

                            UpdateTelbStatusRt _utsRt = new UpdateTelbStatusRt {
                                pCompNo = LoginInfo.wCompNo,
                                pCageCodeIn = LoginInfo.wCageCodeIn,
                                pLogType = wTelbType,
                                pTelebetRid = wTelebetRid,
                                pOperateType = "CAGE",
                                pTelbCustId = wTelbCustomerID,
                                pSessionID = _RollTranDtl.wTelbSessionID,
                                pRollTranID = _rtn.wRollTranRID,
                                pRolling = _RollTranDtl.wRolling,
                                pRtnStatus = 'S',
                                pRtnResponse = "",
                                pUpdBy = _CageUpdateBy ?? 0,
                                pCurrCode = _RollTranDtl.wCurrCode,
                                pExtNo = wExtNo,
                                pCreditType = wCreditType,
                                pRefNoOperate = wOperateRefNo == null ? "" : wOperateRefNo.ToUpper()
                            };

                            UpdateTelbStatus(_utsRt);
                            //UpdateTelbStatusRp _rtn_TelbStatus = await __repository.UpdateTelbStatus(_utsRt);
                        }

                        if (ParamIn is Model.RollingModel) {
                            if (((Model.RollingModel)ParamIn).bFlowCd == "PropsChip") {
                                CallSCMPropsChipFundIn(new PropsChipFundInRt {
                                    pCompNo = LoginInfo.wCompNo,
                                    pCageCodeIn = LoginInfo.wCageCodeIn,
                                    pRollTranRid = _rtn.wRollTranRID ?? 0,
                                    pFundInTranRid = ((Model.RollingModel)ParamIn).wPropsChipRowID ?? 0,
                                    pEPlayType = ((Model.RollingModel)ParamIn).wEPlayType,//2019-02-19 OP#25666 Feature [SCM] 因聯盟E城後晨麗只有一隻籌碼(E城碼)玩好E投及電投所以要在道具碼管理中加入(遊戲類)方便分開2個不同的遊戲 ePropsChipTran add wEPlayType
                                    pTranType = ((Model.RollingModel)ParamIn).wTranType,
                                    pAmount = _RollTranDtl.wRolling,
                                    pCurrCode = _RollTranDtl.wCurrCode,
                                    pChipCode = _RollTranDtl.wChipCode,
                                    pIsEnableSCMv3 = Share.Global.SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "")
                                });
                            }

                            if (((Model.RollingModel)ParamIn).bFlowCd == "SCMv3_PropsChip") {
                                CallSCMTelebetPropsChipFundIn(
                                     (((Model.RollingModel)ParamIn).wPropsChipRowID ?? 0)
                                    , __Guid
                                    , base.UpdateUserRid ?? 0
                                    );

                            }

                            if (((Model.RollingModel)ParamIn).bFlowCd == "CustExtRoll" && _RollTranDtl.wSetType == "KEY") {
                                SetProcessCustExternalRollRp _rtnCustExtRoll = await __repository.SetProcessCustExternalRoll(
                                                                                       new SetProcessCustExternalRollRt {
                                                                                           wLst = new SetProcessCustExternalRollModel[] {
                                                                                        new SetProcessCustExternalRollModel {
                                                                                                wCompNo = LoginInfo.wCompNo,
                                                                                                wSysStage = '3',
                                                                                                wSysStatus = 'S',
                                                                                                wCustExternalRollDtlRid = ((Model.RollingModel)ParamIn).wCustExternalRollDtlRowID ?? 0,
                                                                                                wRollTranRid = _rtn.wRollTranRID ?? 0,
                                                                                                wUpdBy = _CageUpdateBy ?? 0
                                                                                                }
                                                                                            },
                                                                                           bActionType = 'U',
                                                                                           bMainCompNo = LoginInfo.wCompMainNo
                                                                                       });
                            }
                        }



                        if (!string.IsNullOrEmpty(wTelbType)) {
                            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                            _smsModel.RowID = wCustomerRID;
                            _smsModel.pRollTranID = _rtn.wRollTranRID ?? -1;
                            _smsModel.pRolling = _RollTranDtl.wRolling;
                            _smsModel.pExtNo = wExtNo;

                            SendTelbSMS(wTelbType, _smsModel);
                        }


                        if (ParamIn is TelebetRollingRequestModel) {
                            SaveTelebetRollingRequest();
                            Run_ResetCommand();
                            this.PopupClose();
                        }

                        wOperateRefNo = "";
                        wForeignRefNo = "";
                        wBPlayRefNo = "";
                        ResetDetail();
                        ResetAgent();
                        __isSaveRolling = false;

                        GetRollTranDtlListData(_rtn.wRollTranRID.ToString());

                        CallFlow();

                        SaveStatus = "Success";

                        if (_rtn.wAgentMsg != "" && _rtn.wAgentMsg != "OK") {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn.wAgentMsg);
                        }

                    } else {
                        SaveStatus = "Error";

                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn.msg);
                    }

                    #endregion Normal save
                } else {
                    LoadData();

                    SaveStatus = "Cancel";
                }

            } catch (Exception ex) {
                SaveStatus = "Error";

                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.InnerException.Message);

            } finally {
                _PlaceUpdateBy = 0;
                SaveStatus = "";
                __isSaveRolling = false;
                __ConfirmSave = false;
                IsBusy = false;
            }
        }

        private async void SaveData_New() {
            #region BG save
            try {
                IsBusy = true;

                //2018-09-04 OP#20576,會計開戶條件，開戶條件不達標，不可以轉碼
                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SPECIALCREATEACCT", "") == "Y") {
                    //這裡只能選擇同步，因為如果用異步的話，會提前set IOURecordSelected = null;數據會不正確
                    GetAgentIsCreateQualifiedRp _rp = __repository.GetAgentIsCreateQualified(new GetAgentIsCreateQualifiedRt {
                        pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        pCheckType = "ROLLING",
                        pCashChipXML = null

                    });

                    if (_rp.msg == "OK") {
                        if (_rp.wResult != null && _rp.wResult.wIsQualified == "N" && _rp.wResult.wIsShowRemindMessage == "Y") {
                            ShowMessage(DialogType.Error, Lang.global_msgAgentCreateUnqualifiedCannotRolling);
                            return;
                        }
                    } else {
                        ShowMessage(DialogType.Error, _rp.msg);
                        return;
                    }
                }

                long? _rtn_wRollTranRID = 0;
                long? _rtn_wRollTranDtlRID = 0;
                string _rtn_msg = "";
                bool _rtnSuccess = false;

                string _currCode = "";
                string _chipCode = "";

                _currCode = _UcCompanyCurrVM.wCurrCode;
                _chipCode = wChipCode;

                __pRecord = RollingTranData.Where(w => w.wAgentCodeIn == UcAgentVM.wAgentCodeIn && w.wCardCode == UcAgentVM.wCardCode).FirstOrDefault();
                if (__pRecord != null) {
                    _currCode = __pRecord.wCurrCode;
                    _chipCode = __pRecord.wChipCode;
                }

                decimal _ttlRolling = 0;

                if (RollingTranDtlData != null) {
                    _ttlRolling = RollingTranDtlData.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).Sum(s => s.wRolling);
                }

                //LogFatal("\r\n" + LoginInfo.wLoginGuid + "    " + DateTime.UtcNow.AddHours(8) + " SaveData Set Rolling " + UcAgentVM.wAgentCode + UcAgentVM.wCardCode);

                GetRollTranDtlByTranNoResult _RollTranDtl = new GetRollTranDtlByTranNoResult() {
                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    wAgentCode = UcAgentVM.AgentData.wAgentCode,
                    wLineGrp = UcAgentVM.AgentData.wLineGrp,
                    wCName = UcAgentVM.wAgentCName,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCageCName = LoginInfo.wCageCName,
                    wCompNo = LoginInfo.wCompNo,
                    wCardCode = string.IsNullOrEmpty(UcAgentVM.wCardCode) ? string.Empty : UcAgentVM.wCardCode,
                    wCashType = "N",
                    wDate = LoginInfo.wInputDate,
                    wShift = Convert.ToChar(LoginInfo.wInputShift),
                    wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                    wCounter = LoginInfo.wCounter,
                    wCurrCode = _currCode,
                    wChipCode = _chipCode,
                    wRolling = (wSetType) ? ((wCashAmount ?? 0) + (wShareCreditAmount ?? 0) + (wIOUAmount ?? 0) + (wCIOUAmount ?? 0) + (wMTHINTAmount ?? 0)) : (wAmount ?? 0),
                    wCashAmt = wCashAmount ?? 0,
                    wCapitalAmt = wShareCreditAmount ?? 0,
                    wIOUAmt = wIOUAmount ?? 0,
                    wCIOUAmt = wCIOUAmount ?? 0,
                    wMIOUAmt = wMTHINTAmount ?? 0,
                    wIsMthInterestRoll = wCashAmount > 0 ? wIsMthInterestRoll : 'N',
                    wIsLocalCapital = wCashAmount > 0 ? wIsLocalCapital : 'N',
                    wSetType = (wSetType) ? "KEY" : "NORM",
                    wIOURefNo = wIOURefNo ?? "",
                    wRemark = wRemark ?? "",
                    wTranNo = "0",
                    wPrtPage = nuPrtPage,
                    wPrtRow = nuPrtRow,
                    wSeqNo = 1,
                    wDailyBal = 0,
                    wMthBal = 0,
                    wAgentStaffName = agentStaffName ?? "",
                    wRollDateTime = DateTime.UtcNow.AddHours(8),
                    wRefNoOperate = wOperateRefNo == null ? "" : wOperateRefNo.ToUpper(),
                    wRefNoForeign = wForeignRefNo == null ? "" : wForeignRefNo.ToUpper(),
                    wRefNoBPlay = wBPlayRefNo == null ? "" : wBPlayRefNo.ToUpper(),
                    wSettleInstantTranNo = "",
                    wPlayType = wPlayType == null ? "" : wPlayType,
                    wCustType = wCashAmount > 0 ? Convert.ToChar(wIsCustType) : 'N',
                    wTelbSessionID = wTelbSessionID,
                    wUpdBy = (_CageUpdateBy ?? AssignUpdateUserRid) ?? 0,
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wAuthBy = UpdateAuthRid ?? 0,
                    wRollSource = wRollSource ?? "",
                    wGuid = __Guid,
                    wShowType = wShowType,
                    wPassShowTypeCheck = wPassShowTypeCheck,
                    wRollTranRolling = _ttlRolling + ((wSetType) ? ((wCashAmount ?? 0) + (wShareCreditAmount ?? 0) + (wIOUAmount ?? 0) + (wCIOUAmount ?? 0) + (wMTHINTAmount ?? 0)) : (wAmount ?? 0)),
                    wIsSkipNation = Convert.ToChar(wIsSkipNation),
                    wSettleCurrCode = VisSettleCurrCode == Visibility.Visible ? wSettleCurrCode == null ? _currCode : wSettleCurrCode : _currCode,
                    wPlaceUpdBy = _PlaceUpdateBy ?? 0
                };

                decimal _CapitalKey = ((wCashAmount ?? 0) + (wShareCreditAmount ?? 0) + (wIOUAmount ?? 0) + (wCIOUAmount ?? 0) + (wMTHINTAmount ?? 0));

                LogFatal(
                "\r\n" +
                string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                string.Concat("\r\n User id : ", (_CageUpdateBy ?? AssignUpdateUserRid) ?? 0) +
                string.Concat("\r\n Process : ", "  SaveData Set Rolling ") +
                string.Concat("\r\n Log Guid : ", __Guid) +
                string.Concat("\r\n Log Agent : ", _RollTranDtl.wAgentCodeIn + " " + _RollTranDtl.wAgentCode + " " + _RollTranDtl.wCardCode) +
                string.Concat("\r\n Log Agent Name : ", _RollTranDtl.wCName) +

                string.Concat("\r\n Log CurrCode : ", _RollTranDtl.wCurrCode) +
                string.Concat("\r\n Log ChipCode : ", _RollTranDtl.wChipCode) +
                string.Concat("\r\n Log wRolling : ", _RollTranDtl.wRolling) +

                string.Concat("\r\n Log Key : ", _RollTranDtl.wSetType) +
                string.Concat("\r\n Log wAmount : ", wAmount) +
                string.Concat("\r\n Log wCashAmount : ", wCashAmount) +
                string.Concat("\r\n Log wShareCreditAmount : ", wShareCreditAmount) +
                string.Concat("\r\n Log wCIOUAmount : ", wCIOUAmount) +
                string.Concat("\r\n Log wIOUAmount : ", wIOUAmount) +
                string.Concat("\r\n Log wMTHINTAmount : ", wMTHINTAmount) +
                "\r\n"
                );

                CreatePopup(typeof(View.Popup.PopupRollingConfirmView), ViewModelCode.COUNTERROLLINGCONFIRM, new Model.RollingConfirmModel() {
                    wRollingCard = _RollTranDtl.wAgentCode + _RollTranDtl.wCardCode,
                    wCName = _RollTranDtl.wCName,
                    wCurrCode = _RollTranDtl.wCurrCode,
                    wRolling = _RollTranDtl.wRolling,
                    wRemark = _RollTranDtl.wRemark,
                    wIsKey = _RollTranDtl.wSetType == "KEY"
                });

                if (__ConfirmSave) {

                    //send message
                    if (LoginInfo.wIsCounter) {
                        Func.SendMoniterMessage(new DualMonDataModel() {
                            wAgentCode = _RollTranDtl.wAgentCode + _RollTranDtl.wCardCode,
                            wAgentCName = _RollTranDtl.wCName,
                            wType = "ROLLING",
                            wCurDateTime = _RollTranDtl.wRollDateTime,
                            wAmount = _RollTranDtl.wRolling,
                            wChipCode = _RollTranDtl.wChipCode,
                            wCurrCode = _RollTranDtl.wCurrCode,
                            wTotalAmount = _RollTranDtl.wRollTranRolling
                        });

                        PostIPad3Bo(IPAD3BOType.Post_Rolling, new Ipad3Bo_PostAgentRollingActionModel() {
                            pdevice = LoginInfo.wDevice,
                            ptoken = "",
                            wAccountType = UcAgentVM.AgentData.wAccountType,
                            wAgentCodeIn = _RollTranDtl.wAgentCodeIn,
                            wAgentCode = _RollTranDtl.wAgentCode + _RollTranDtl.wCardCode,
                            wCName = _RollTranDtl.wCName,
                            wLanguage = UcAgentVM.AgentData.wLang1,
                            pAgentType_AP = "A",
                            wCurrCode = _RollTranDtl.wCurrCode,
                            wRolling = _RollTranDtl.wRolling,
                            wTtlRolling = _RollTranDtl.wRollTranRolling ?? 0

                        });
                    }



                    List<GetRollTranDtlByTranNoResult> RollTranDtlLst = new List<GetRollTranDtlByTranNoResult>() { _RollTranDtl };
                    ERollTranRecordInsertXMLRt rt = new ERollTranRecordInsertXMLRt() { pData = RollTranDtlLst.ToArray(), pCompNo = LoginInfo.wCompNo, bUserLineGrp = UcAgentVM.AgentData.wLineGrp };
                    //LogFatal("\r\n" + LoginInfo.wLoginGuid + "    " + DateTime.UtcNow.AddHours(8) + " SaveData ERollTranRecordInsertXML " + UcAgentVM.wAgentCode + UcAgentVM.wCardCode);

                    LogFatal(
                    "\r\n" +
                    string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                    string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                    string.Concat("\r\n User id : ", (_CageUpdateBy ?? AssignUpdateUserRid) ?? 0) +
                    string.Concat("\r\n Process : ", "  SaveData ERollTranRecordInsertXML ") +
                    string.Concat("\r\n Log Guid : ", __Guid) +
                    string.Concat("\r\n Log Agent : ", _RollTranDtl.wAgentCodeIn + " " + _RollTranDtl.wAgentCode + " " + _RollTranDtl.wCardCode) +
                    string.Concat("\r\n Log Agent Name : ", _RollTranDtl.wCName) +

                    string.Concat("\r\n Log CurrCode : ", _RollTranDtl.wCurrCode) +
                    string.Concat("\r\n Log ChipCode : ", _RollTranDtl.wChipCode) +
                    string.Concat("\r\n Log wRolling : ", _RollTranDtl.wRolling) +

                    string.Concat("\r\n Log Key : ", _RollTranDtl.wSetType) +
                    string.Concat("\r\n Log wAmount : ", wAmount) +
                    string.Concat("\r\n Log wCashAmount : ", wCashAmount) +
                    string.Concat("\r\n Log wShareCreditAmount : ", wShareCreditAmount) +
                    string.Concat("\r\n Log wCIOUAmount : ", wCIOUAmount) +
                    string.Concat("\r\n Log wIOUAmount : ", wIOUAmount) +
                    string.Concat("\r\n Log wMTHINTAmount : ", wMTHINTAmount) +
                    "\r\n"
                    );

                    #region 綜合

                    bool _IsTransfer = (wShowType == "BG" && _CapitalKey != 0);

                    TransferCentreModel pTCM = new TransferCentreModel();

                    if (_IsTransfer) {

                        TransferModel pTM = new TransferModel();

                        pTM.wMainCompNo = LoginInfo.wCompMainNo;
                        pTM.wMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                        pTM.wMainCounter = LoginInfo.wCounterMain;

                        pTM.wCompNo = LoginInfo.wCompNo;
                        pTM.wCageCodeIn = LoginInfo.wCageCodeIn;
                        pTM.wCounter = LoginInfo.wCounter;

                        pTM.wUpdBy = (_CageUpdateBy ?? AssignUpdateUserRid) ?? 0;
                        pTM.wAuthBy = UpdateAuthRid;
                        pTM.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                        pTM.wCheckGuid = 'Y';

                        //----------------------------------------------------------------//
                        string _Remark = "";
                        if (_CapitalKey < 0)
                            _Remark = string.Concat("[" + UcAgentVM.wAgentCode_DisPlay, " ", "存卡退碼 ", Lang.global_txtAmount10k, " ", Convert_10K(_CapitalKey), " ", SysInfo.CurrencyList.Where(q => q.wCurrCode == _currCode & q.wToCurrCode == "HKD").Select(s => s.wCName).FirstOrDefault(), "]");
                        else
                            _Remark = string.Concat("[" + UcAgentVM.wAgentCode_DisPlay, " ", "提卡轉碼 ", Lang.global_txtAmount10k, " ", Convert_10K(_CapitalKey), " ", SysInfo.CurrencyList.Where(q => q.wCurrCode == _currCode & q.wToCurrCode == "HKD").Select(s => s.wCName).FirstOrDefault(), "]");


                        pTM.wDepositor = UcAgentVM.wAgentCName;
                        pTM.wFuncCd = FunctionCd;
                        pTM.TransferDtl = new List<TransferModelDtl>();
                        pTM.wSearchOverSea = 'N';
                        pTM.wRemark = _Remark;
                        pTM.wSMSRemark = "";
                        pTM.wRateBase = 'D';
                        pTM.wCanVoid = 'Y';


                        if (_CapitalKey > 0) {
                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                TranID = 1,
                                DtlID = 1,
                                wTranSeq = 1,
                                wTransferTranType = TransferTranType.FROM,
                                wTransferType = TransferType.CAPITAL,
                                RowID = 0,
                                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                wType = "G",
                                wCompNo = LoginInfo.wCompNo,
                                wCageCodeIn = LoginInfo.wCageCodeIn,
                                wCounter = LoginInfo.wCounter,
                                wAmount = _CapitalKey,
                                wCurrCode = _currCode,
                                wFxRate = 1,
                                wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == _currCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 0,
                                wRefNo = "",
                                wRemark = _Remark,
                                wSysRemark = _Remark
                            });

                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                TranID = 1,
                                DtlID = 2,
                                wTranSeq = 2,
                                wTransferTranType = TransferTranType.TO,
                                wTransferType = TransferType.CASH,
                                RowID = 0,
                                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                wType = "",
                                wCompNo = LoginInfo.wCompNo,
                                wCageCodeIn = LoginInfo.wCageCodeIn,
                                wCounter = LoginInfo.wCounter,
                                wAmount = _CapitalKey,
                                wCurrCode = _currCode,
                                wFxRate = 1,
                                wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == _currCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 0,
                                wRefNo = "",
                                wRemark = _Remark,
                                wSysRemark = _Remark,
                                CapitalDtl = new CapitalTranDtl() { DtlID = 2 }
                            });
                        } else if (_CapitalKey < 0) {
                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                TranID = 1,
                                DtlID = 1,
                                wTranSeq = 1,
                                wTransferTranType = TransferTranType.FROM,
                                wTransferType = TransferType.CASH,
                                RowID = 0,
                                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                wType = "",
                                wCompNo = LoginInfo.wCompNo,
                                wCageCodeIn = LoginInfo.wCageCodeIn,
                                wCounter = LoginInfo.wCounter,
                                wAmount = _CapitalKey * -1,
                                wCurrCode = _currCode,
                                wFxRate = 1,
                                wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == _currCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 0,
                                wRefNo = "",
                                wRemark = _Remark,
                                wSysRemark = _Remark
                            });

                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                TranID = 1,
                                DtlID = 2,
                                wTranSeq = 2,
                                wTransferTranType = TransferTranType.TO,
                                wTransferType = TransferType.CAPITAL,
                                RowID = 0,
                                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                wType = "G",
                                wCompNo = LoginInfo.wCompNo,
                                wCageCodeIn = LoginInfo.wCageCodeIn,
                                wCounter = LoginInfo.wCounter,
                                wAmount = _CapitalKey * -1,
                                wCurrCode = _currCode,
                                wFxRate = 1,
                                wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == _currCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 0,
                                wRefNo = "",
                                wRemark = _Remark,
                                wSysRemark = _Remark,
                                CapitalDtl = new CapitalTranDtl() { DtlID = 2 }
                            });
                        }


                        pTCM.pTM = pTM;
                    }

                    #endregion

                    SetCounterRollingRt bgRt = new SetCounterRollingRt() {
                        pRollingXML = RollTranDtlLst.ToArray(),
                        pTransferXML = _IsTransfer ? pTCM.pTM : null,
                        pGUID = __Guid,
                        pTryRun = 'Y',
                        pIsTransfer = _IsTransfer ? 'Y' : 'N'

                    };


                    SetCounterRollingRp _rp = await __repository.SetCounterRollingAsync(bgRt);


                    if (_rp.ErrCode == 0) {

                        if (_IsTransfer) {

                            pTCM.TransferCentreResult = new System.Collections.ObjectModel.ObservableCollection<Base.BaseService.SetTransferCentreResult>();

                            if (_rp.wLst != null)
                                _rp.wLst.ToList().ForEach(e => pTCM.TransferCentreResult.Add(e.CastWithPropertyNames<Base.BaseService.SetTransferCentreResult>()));


                            bool rtn = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupTransferCentreView), "COUNTERROLLINGCHECKIN", pTCM);

                            pTCM.pTM.wAuthBy = __UpdateAuthRid;

                            SetCounterRollingRp _rp_Confirm = new SetCounterRollingRp();
                            if (rtn) {
                                bgRt.pTryRun = 'N';
                                _rp_Confirm = await __repository.SetCounterRollingAsync(bgRt);
                                if (_rp_Confirm.ErrCode == 0) {
                                    _rtnSuccess = true;
                                    _rtn_msg = _rp_Confirm.msg;
                                    _rtn_wRollTranDtlRID = _rp_Confirm.wRollTranDtlRID;
                                    _rtn_wRollTranRID = _rp_Confirm.wRollTranRID;
                                } else {
                                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp_Confirm.msg);
                                }

                            } else {
                                ShowMessage(DialogType.Information, Lang.global_btnCancel);
                            }

                        } else {
                            _rtnSuccess = true;
                            _rtn_msg = _rp.msg;
                            _rtn_wRollTranDtlRID = _rp.wRollTranDtlRID;
                            _rtn_wRollTranRID = _rp.wRollTranRID;
                        }

                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                    }

                    if (_rtnSuccess) {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                        GetRollingCashResult _rollingCash = new GetRollingCashResult();
                        GetRollingCashRt _GetRollingCashRt = new GetRollingCashRt() { pRollTranDtlRID = (long)_rtn_wRollTranDtlRID };
                        GetRollingCashRp _GetRollingCashRp = __repository.GetRollingCash(_GetRollingCashRt);
                        if (_GetRollingCashRp.wLst != null && _GetRollingCashRp.wLst.Count() > 0) {
                            _rollingCash = _GetRollingCashRp.wLst.FirstOrDefault();
                            _RollTranDtl.wCageDailyBal = _rollingCash.wCageDailyBal ?? 0;
                            _RollTranDtl.wRollTranRolling = _rollingCash.wRollTranBal ?? 0;
                        }
                        if ((wIsMthInterestRoll != 'Y' && (_rollingCash.wRollingCashAmt ?? 0) != 0) || ((_rollingCash.wRollingCashRtnAmt ?? 0) != 0))
                            SendSMS((long)_rtn_wRollTranDtlRID);
                        if (__isSavePrintSlip) {
                            SetSlip(_RollTranDtl);
                            //if (!string.IsNullOrEmpty(_rollingCash.wBPlayRefNo))
                            //    SetBPlaySlip(RollTranDtl, _rollingCash.wBPlayRefNo, _rollingCash.wBPlayAgentPortionStr, _rollingCash.wCapital ?? 0, _rollingCash.wCapLimitAmt ?? 0);
                            __isSavePrintSlip = false;
                        }

                        SetAgentFollowForMDClientRp _afrp = await __repository.SetAgentFollowForMDClientAsync(new SetAgentFollowForMDClientRt() {
                            pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            pUpdBy = _CageUpdateBy ?? 0
                        });

                        if (_afrp.msg == "OK" && _afrp.wLst.Count() > 0) {
                            SendFirstRollFollowSMS(_afrp.wLst.FirstOrDefault());

                            var _ADAccount = new Dictionary<long, string>();
                            _ADAccount.Add(_afrp.wLst.FirstOrDefault().wUsrRid ?? 0, _afrp.wLst.Select(s => s.wADAccount).FirstOrDefault() ?? "");

                            SendAgentFollowUpdSMS(new SMSAgentFollowUpdModel() {
                                wAgentCodeIn = _afrp.wLst.Select(s => s.wAgentCodeIn).FirstOrDefault() ?? "",
                                wType = Lang.txtSMSAGENTFOLLOWUPD_NEW,
                                wDateTime = DateTime.UtcNow.AddHours(8),
                                wCompNo = LoginInfo.wCompNo,
                                wAgentFollow = string.Format("{0}", "<wtxtMDFollow>：" + _afrp.wLst.Select(s => s.wTeamName).FirstOrDefault() ?? "" + "-" + _afrp.wLst.Select(s => s.wUsrCName).FirstOrDefault() ?? ""),
                                wADAccounts = _ADAccount
                            });

                            if (!string.IsNullOrEmpty(_afrp.wLst.Select(s => s.wAgentCodeIn).FirstOrDefault())) {//2018-03-23 R#45990,R#16177,Feature 新開戶及新會籍SMS 介紹助理部分
                                SendIntroduceFollowStaffSMS(_afrp.wLst.Select(s => s.wAgentCodeIn).FirstOrDefault());
                            }
                        }

                        LoadData(true);

                        if (_RollTranDtl.wTelbSessionID != null && _RollTranDtl.wSetType == "KEY") {
                            //long? _SessionID = (_RollTranDtl.wTelbSessionID ?? -1);

                            UpdateTelbStatusRt _utsRt = new UpdateTelbStatusRt {
                                pCompNo = LoginInfo.wCompNo,
                                pCageCodeIn = LoginInfo.wCageCodeIn,
                                pLogType = wTelbType,
                                pTelebetRid = wTelebetRid,
                                pOperateType = "CAGE",
                                pTelbCustId = wTelbCustomerID,
                                pSessionID = _RollTranDtl.wTelbSessionID,
                                pRollTranID = _rtn_wRollTranRID,
                                pRolling = _RollTranDtl.wRolling,
                                pRtnStatus = 'S',
                                pRtnResponse = "",
                                pUpdBy = (_CageUpdateBy ?? AssignUpdateUserRid) ?? 0,
                                pCurrCode = _RollTranDtl.wCurrCode,
                                pExtNo = wExtNo,
                                pCreditType = wCreditType,
                                pRefNoOperate = wOperateRefNo == null ? "" : wOperateRefNo.ToUpper()
                            };

                            UpdateTelbStatus(_utsRt);
                            //UpdateTelbStatusRp _rtn_TelbStatus = await __repository.UpdateTelbStatus(_utsRt);
                        }

                        if (ParamIn is Model.RollingModel) {
                            if (((Model.RollingModel)ParamIn).bFlowCd == "PropsChip") {
                                CallSCMPropsChipFundIn(new PropsChipFundInRt {
                                    pCompNo = LoginInfo.wCompNo,
                                    pCageCodeIn = LoginInfo.wCageCodeIn,
                                    pRollTranRid = _rtn_wRollTranRID ?? 0,
                                    pFundInTranRid = ((Model.RollingModel)ParamIn).wPropsChipRowID ?? 0,
                                    pTranType = ((Model.RollingModel)ParamIn).wTranType,
                                    pEPlayType = ((Model.RollingModel)ParamIn).wEPlayType,//--2019-02-19 OP#25666 因聯盟E城後晨麗只有一隻籌碼(E城碼)玩好E投及電投所以要在道具碼管理中加入(遊戲類)方便分開2個不同的遊戲 ePropsChipTran add wEPlayType
                                    pAmount = _RollTranDtl.wRolling,
                                    pCurrCode = _RollTranDtl.wCurrCode,
                                    pChipCode = _RollTranDtl.wChipCode,
                                    pIsEnableSCMv3 = Share.Global.SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "")
                                });
                            }

                            if (((Model.RollingModel)ParamIn).bFlowCd == "SCMv3_PropsChip") {
                                PropsChipFundInRt _pRt_SCMv3_PropsChip = new PropsChipFundInRt();
                                _pRt_SCMv3_PropsChip.pCompNo = LoginInfo.wCompNo;
                                _pRt_SCMv3_PropsChip.pCageCodeIn = LoginInfo.wCageCodeIn;
                                _pRt_SCMv3_PropsChip.pRollTranRid = _rtn_wRollTranRID ?? 0;
                                _pRt_SCMv3_PropsChip.pFundInTranRid = ((Model.RollingModel)ParamIn).wPropsChipRowID ?? 0;
                                _pRt_SCMv3_PropsChip.pTranType = ((Model.RollingModel)ParamIn).wTranType;
                                _pRt_SCMv3_PropsChip.pEPlayType = ((Model.RollingModel)ParamIn).wEPlayType;//--2019-02-19 OP#25666 因聯盟E城後晨麗只有一隻籌碼(E城碼)玩好E投及電投所以要在道具碼管理中加入(遊戲類)方便分開2個不同的遊戲 ePropsChipTran add wEPlayType
                                _pRt_SCMv3_PropsChip.pAmount = _RollTranDtl.wRolling;
                                _pRt_SCMv3_PropsChip.pCurrCode = _RollTranDtl.wCurrCode;
                                _pRt_SCMv3_PropsChip.pChipCode = _RollTranDtl.wChipCode;
                                _pRt_SCMv3_PropsChip.pIsEnableSCMv3 = Share.Global.SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "");

                                CallSCMPropsChipFundIn(_pRt_SCMv3_PropsChip);
                            }

                            if (((Model.RollingModel)ParamIn).bFlowCd == "CustExtRoll" && _RollTranDtl.wSetType == "KEY") {
                                SetProcessCustExternalRollRp _rtnCustExtRoll = await __repository.SetProcessCustExternalRoll(
                                                                                       new SetProcessCustExternalRollRt {
                                                                                           wLst = new SetProcessCustExternalRollModel[] {
                                                                                        new SetProcessCustExternalRollModel {
                                                                                                wCompNo = LoginInfo.wCompNo,
                                                                                                wSysStage = '3',
                                                                                                wSysStatus = 'S',
                                                                                                wCustExternalRollDtlRid = ((Model.RollingModel)ParamIn).wCustExternalRollDtlRowID ?? 0,
                                                                                                wRollTranRid = _rtn_wRollTranRID ?? 0,
                                                                                                wUpdBy =(_CageUpdateBy ?? AssignUpdateUserRid) ?? 0
                                                                                                }
                                                                                            },
                                                                                           bActionType = 'U',
                                                                                           bMainCompNo = LoginInfo.wCompMainNo
                                                                                       });
                            }
                        }

                        if (!string.IsNullOrEmpty(wTelbType)) {
                            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                            _smsModel.RowID = wCustomerRID;
                            _smsModel.pRollTranID = _rtn_wRollTranRID ?? -1;
                            _smsModel.pRolling = _RollTranDtl.wRolling;
                            _smsModel.pExtNo = wExtNo;

                            SendTelbSMS(wTelbType, _smsModel);
                        }
                        wOperateRefNo = "";
                        wForeignRefNo = "";
                        wBPlayRefNo = "";
                        ResetDetail();
                        ResetAgent();
                        __isSaveRolling = false;

                        GetRollTranDtlListData(_rtn_wRollTranRID.ToString());

                        CallFlow();

                        SaveStatus = "Success";
                    }

                    #endregion BG save
                } else {
                    LoadData();

                    SaveStatus = "Cancel";
                }

            } catch (Exception ex) {
                SaveStatus = "Error";

                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + ex.InnerException.Message);

            } finally {
                _PlaceUpdateBy = 0;
                SaveStatus = "";
                __isSaveRolling = false;
                __ConfirmSave = false;
                IsBusy = false;
            }

        }

        private async void SaveTelebetRollingRequest() {
            GetTelebetRollingRequestResult rt = new GetTelebetRollingRequestResult();
            rt.RowID = ((TelebetRollingRequestModel)ParamIn).bRowID;
            rt.wCompNo = ((TelebetRollingRequestModel)ParamIn).bCompNo;
            rt.wCurDateTime = DateTime.Now;
            rt.wCustomerRid = ((TelebetRollingRequestModel)ParamIn).wCustomerRid;
            rt.wRollTranRid = ((TelebetRollingRequestModel)ParamIn).wRollTranRid;
            rt.wRequestUpdBy = _CageUpdateBy ?? 0;
            rt.wUpdBy = _CageUpdateBy ?? 0;
            rt.wUpdDt = DateTime.Now;
            rt.wAmount = wAmount ?? 0;
            rt.wStatus = 'C';

            SetTelebetRollingRequestRp _rp = await __repository.SetTelebetRollingRequest(rt, 'U');

            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
            }
        }

        private async void UpdateTelbStatus(UpdateTelbStatusRt pRt) {
            await __repository.UpdateTelbStatus(pRt);
        }

        private async void CallSCMPropsChipFundIn(PropsChipFundInRt pRt) {
            await __repository.PropsChipFundIn(pRt);
        }

        private async void CallSCMTelebetPropsChipFundIn(long telebetPropsChipRowId, string inputGuid, long pUpdBy) {
            //await __repository.PropsChipFundIn(pRt);
            await __repository.SetTelebetPropsChipTranByRowIdAsync(telebetPropsChipRowId, inputGuid, pUpdBy);
        }

        private void SendSMS(long wRollTranDtlRID) {
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
            _smsModel.SMSType = SMSTemplateType.SMS_ROLLING_CASH;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            _smsModel.RowID = wRollTranDtlRID;
            _smsModel.pUpdBy = _CageUpdateBy ?? 0;
            smsModelList.Add(_smsModel);
            BaseSetSMS(smsModelList);
        }

        private void SendTelbSMS(string pTelebetType, Share.Models.SMS.SetSMSModel pSetSMSModel) {
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            if (pTelebetType == "BUYCHIP" || pTelebetType == "ADDCAPITAL") {
                _smsModel.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                _smsModel.SMSType = SMSTemplateType.SMS_TELB_BUYCHIP;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.RowID = pSetSMSModel.RowID;
                _smsModel.pRollTranID = pSetSMSModel.pRollTranID;
                _smsModel.pUpdBy = _CageUpdateBy ?? 0;
                _smsModel.pRolling = ((Model.RollingModel)ParamIn).wAmount;
                _smsModel.pExtNo = pSetSMSModel.pExtNo;
                smsModelList.Add(_smsModel);
                BaseSetSMS(smsModelList);
            } else if (pTelebetType == "BUYCHIPONCE") {
                _smsModel.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                _smsModel.SMSType = SMSTemplateType.SMS_TELB_OTBUYCHIP;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.RowID = pSetSMSModel.RowID;
                _smsModel.pRollTranID = pSetSMSModel.pRollTranID;
                _smsModel.pUpdBy = _CageUpdateBy ?? 0;
                _smsModel.pRolling = ((Model.RollingModel)ParamIn).wAmount;
                smsModelList.Add(_smsModel);
                BaseSetSMS(smsModelList);
            }
        }

        private void SendFirstRollFollowSMS(SetAgentFollowForMDClientResult _firstRoll) {
            if (_firstRoll != null) {
                List<SetSMSModel> smsModelList = new List<SetSMSModel>();

                SetSMSModel _smsModel = new SetSMSModel();
                _smsModel.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                _smsModel.SMSType = SMSTemplateType.SMS_FIRST_ROLL_FOLLOW;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.pUpdBy = _CageUpdateBy ?? 0;
                _smsModel.pSMSFirstRollFollowModel = _firstRoll.CastWithPropertyNames<SMSFirstRollFollowModel>();
                smsModelList.Add(_smsModel);
                BaseSetSMS(smsModelList);
            }
        }

        private void SendAgentFollowUpdSMS(SMSAgentFollowUpdModel _model) {
            Task.Run(async () => {
                await Task.Delay(1);
                List<SetSMSModel> smsModelList = new List<SetSMSModel>();

                SetSMSModel _smsModel = new SetSMSModel();
                _smsModel.wAgentCodeIn = _model.wAgentCodeIn;
                _smsModel.SMSType = SMSTemplateType.SMS_AGENT_FOLLOW_UPD;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.pUpdBy = _CageUpdateBy ?? 0;
                _smsModel.pSMSAgentFollowUpdModel = _model;
                smsModelList.Add(_smsModel);
                BaseSetSMS(smsModelList);
            });

        }

        private async void SendIntroduceFollowStaffSMS(string pAgentCodeIn) {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SMS_INTRODUCE_FOLLOWSTAFF", "") == "Y") {
                GetSMSIntroduceFollowStaffTemplateTypeRp _rp = await __repository.GetSMSIntroduceFollowStaffTemplateType(new GetSMSIntroduceFollowStaffTemplateTypeRt() {
                    pAgentCodeIn = pAgentCodeIn
                });
                if (_rp.msg == "OK") {
                    GetSMSIntroduceFollowStaffTemplateTypeResult _result = new GetSMSIntroduceFollowStaffTemplateTypeResult();
                    if (_rp.wLst.Count() > 0) {
                        _result = _rp.wLst.FirstOrDefault();
                    }

                    if (_result.wIsNeedSend == "Y") {
                        List<SetSMSModel> smsModelList = new List<SetSMSModel>();

                        SetSMSModel _smsModel = new SetSMSModel();
                        _smsModel.wAgentCodeIn = pAgentCodeIn;
                        _smsModel.SMSType = SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.ActionType = 'I';
                        _smsModel.pUpdBy = _CageUpdateBy ?? 0;
                        _smsModel.pResult = _result.wTemplateType;
                        smsModelList.Add(_smsModel);
                        BaseSetSMS(smsModelList);
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                }
            }
        }

        private void SetSlip(GetRollTranDtlByTranNoResult RollTranDtl) {
            DateTimeToLocalConverter _localDatetimeConverter = new DateTimeToLocalConverter();

            GetCounterRollingRollTranResult _rr = RollingTranData.Where(q => q.wTranNo == RollTranDtl.wTranNo).FirstOrDefault();

            rtbPrintContent = new RichTextBox();
            string richTextData = LoginInfo.wLineGrpCompCName + "\r\n";
            string _currChipStr = " " + RollTranDtl.wChipCode + "/" + RollTranDtl.wCurrCode;
          
            if (_rr != null && _rr.wIsHiddenPlay == 'Y') {
                richTextData += Lang.wAgent + ": " + _rr.wATARefNo + "\r\n";
            } else {
                richTextData += Lang.wAgent + ": " + RollTranDtl.wAgentCode + RollTranDtl.wCardCode + "\r\n";
            }

            richTextData += Lang.wRollDateTime + ": " + ((DateTime)_localDatetimeConverter.Convert(RollTranDtl.wRollDateTime, null, null, null)).ToString(ConstantString.STR_DATETIME) + "\r\n";
            if (RollTranDtl.wSetType == "KEY") {

                GetRollingTranDtlByTranNoRt _rt = new GetRollingTranDtlByTranNoRt() {
                    pTranNo = RollTranDtl.wTranNo, pRowID = RollTranDtl.RowID
                };
                GetRollTranDtlByTranNo_PrintRp _u = __repository.GetRollTranDtlByTranNo_Print(_rt);

                if (_u.wRecordCount > 0 && _u.msg == "OK") {

                    GetRollTranDtlByTranNo_PrintResult _printdtl = _u.wLst.FirstOrDefault();
                    string _printAmt = "";
                    if (_printdtl.wCapitalAmt != 0) _printAmt += string.Format("{0} ({1}) ", Func.GetValueByBase(_printdtl.wCapitalAmt).ToString(ConstantString.STR_AMT_FORMAT), "M");
                    if (_printdtl.wCashAmt != 0) _printAmt += string.Format("{0} ({1}) ", Func.GetValueByBase(_printdtl.wCashAmt).ToString(ConstantString.STR_AMT_FORMAT), "C");    // Lang.cashShort
                    if (_printdtl.wIOUAmt != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(_printdtl.wIOUAmt).ToString(ConstantString.STR_AMT_FORMAT), "M");   // IOU
                    if (_printdtl.wCIOUAmt != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(_printdtl.wCIOUAmt).ToString(ConstantString.STR_AMT_FORMAT), "M");    // Lang.ciouShort
                    if (_printdtl.wMIOUAmt != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(_printdtl.wMIOUAmt).ToString(ConstantString.STR_AMT_FORMAT), "M");

                    //PRINT MORE DETAIL HERE
                    richTextData += Lang.wRolling_10K + ": " + _printAmt + _currChipStr + "\r\n";
                } else {
                    richTextData += Lang.wRolling_10K + ": " + Func.GetValueByBase(RollTranDtl.wRolling).ToString(ConstantString.STR_AMT_FORMAT) + _currChipStr + "\r\n";
                }

            } else {
                richTextData += Lang.wRolling_10K + ": " + Func.GetValueByBase(RollTranDtl.wRolling).ToString(ConstantString.STR_AMT_FORMAT) + _currChipStr + "\r\n";
            }
            //richTextData += Lang.wDailyBal + ": " + Func.GetValueByBase(RollTranDtl.wCageDailyBal).ToString(ConstantString.STR_AMT_FORMAT) + _currChipStr + "\r\n";
            richTextData += Lang.wGame10K + ": " + Func.GetValueByBase(RollTranDtl.wRollTranRolling).ToString(ConstantString.STR_AMT_FORMAT) + _currChipStr + "\r\n";
            string promoterRefNo = PromoterRefNoOptLst.Options.Where(opt => opt.Key.Equals(LoginInfo.wCompNo.ToString())).Select(opt => opt.Title).FirstOrDefault();
            if (!string.IsNullOrWhiteSpace(promoterRefNo))
                richTextData += promoterRefNo + "\r\n";
            FlowDocument myFlowDoc = new FlowDocument();

            rtbPrintContenttxt = richTextData;

            //if (PrintQRCode) {
            //    var _str = selectedRollTran.wAgentCode + "|" + selectedRollTran.wCardCode + "|" + selectedRollTran.wCName;
            //    Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            //    _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
            //    string _encryptedStr = _symCrpt.Encrypt(_str).Replace('=', ';');
            //    var _qrCode = Utils.StringToQRCode("``a" + Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z");

            //    BasePrintSlipWithQRCode(rtbPrintContenttxt, _qrCode, RollTranDtl.wAgentCode + " " + RollTranDtl.wCardCode, LoginInfo.wPrinterRolling);
            //} else {
            BasePrintSlip(rtbPrintContenttxt, LoginInfo.wPrinterRolling);
            //}

            //Print(LoginInfo.wPrinterRolling, _printDoc_PrintPage, _printDoc_EndPrint);
        }

        private void SetSlipMulti(ObservableCollection<GetRollTranDtlByTranNoResult> AllRollingTranDtlData, bool IsBySection) {
            if (AllRollingTranDtlData != null) {

                int _tmpSeqNo = AllRollingTranDtlData.Count();
                DateTimeToLocalConverter _localDatetimeConverter = new DateTimeToLocalConverter();
                List<GetRollTranDtlByTranNoResult> RollDtlLst = AllRollingTranDtlData.ToList();

                GetCounterRollingRollTranResult _rt = RollingTranData.Where(q => q.wTranNo == AllRollingTranDtlData.FirstOrDefault().wTranNo).FirstOrDefault();

                string richTextData = "";
                richTextData += LoginInfo.wLineGrpCompCName + "\r\n";
                if (_rt != null && _rt.wIsHiddenPlay == 'Y') {
                    richTextData += Lang.wAgent + ": " + _rt.wATARefNo + "\r\n";
                } else {
                    richTextData += Lang.wAgent + ": " + AllRollingTranDtlData.FirstOrDefault().wAgentCode + AllRollingTranDtlData.FirstOrDefault().wCardCode + "\r\n";
                }
                
                richTextData += Lang.txtPrintTime + ": " + DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE) + "\r\n";
                richTextData += AllRollingTranDtlData.FirstOrDefault().wChipCode + "/" + AllRollingTranDtlData.FirstOrDefault().wCurrCode + "\r\n";
                richTextData += Lang.txtRollingSummaryPrintTableHeader + "\r\n";

                foreach (GetRollTranDtlByTranNoResult rollDtlData in AllRollingTranDtlData) {
                    if (!IsBySection) {
                        richTextData += rollDtlData.wSeqNo.ToString("000") + "     " +
                            ((DateTime)_localDatetimeConverter.Convert(rollDtlData.wRollDateTime, null, null, null)).ToString(ConstantString.STR_DATE_HOURMIN) + " " +
                            ShowNumberInString(rollDtlData.wRolling) +
                            ShowNumberInString(rollDtlData.wRollTranRolling ?? 0) +
                            ShowNumberInString(rollDtlData.wDailyBal) + "\r\n";
                    } else {
                        richTextData += _tmpSeqNo.ToString("000") + "     " +
                            ((DateTime)_localDatetimeConverter.Convert(rollDtlData.wRollDateTime, null, null, null)).ToString(ConstantString.STR_DATE_HOURMIN) + " " +
                            ShowNumberInString(rollDtlData.wRolling) +
                            ShowNumberInString(AllRollingTranDtlData.Where(x => x.wRollDateTime <= rollDtlData.wRollDateTime).Sum(x => x.wRolling)) +
                            ShowNumberInString(rollDtlData.wDailyBal) + "\r\n";
                        _tmpSeqNo--;
                    }
                    if (!string.IsNullOrEmpty(rollDtlData.wRemark)) {
                        richTextData += Lang.wRemark + ": " + rollDtlData.wRemark + "\r\n";
                    }
                }
                string promoterRefNo = PromoterRefNoOptLst.Options.Where(opt => opt.Key.Equals(LoginInfo.wCompNo.ToString())).Select(opt => opt.Title).FirstOrDefault();
                if (!string.IsNullOrWhiteSpace(promoterRefNo))
                    richTextData += promoterRefNo + "\r\n";
                rtbPrintContenttxt = richTextData;



                //if (PrintQRCode) {

                //    var _str = selectedRollTran.wAgentCode + "|" + selectedRollTran.wCardCode + "|" + selectedRollTran.wCName;
                //    Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                //    _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
                //    string _encryptedStr = _symCrpt.Encrypt(_str).Replace('=', ';');
                //    var _qrCode = Utils.StringToQRCode("``a" + Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z");

                //    BasePrintSlipWithQRCode(rtbPrintContenttxt, _qrCode, AllRollingTranDtlData.FirstOrDefault().wAgentCode + " " + AllRollingTranDtlData.FirstOrDefault().wCardCode, LoginInfo.wPrinterRolling);
                //} else {
                BasePrintSlip(rtbPrintContenttxt, LoginInfo.wPrinterRolling);
                //}
            }
        }

        private string ShowNumberInString(decimal num) {
            return (num % 10000 == 0) ? Convert.ToInt32(Func.GetValueByBase((decimal)num)).ToString().PadLeft(8) + Lang.global_txtTenk :
                    (Func.GetValueByBase((decimal)num) != 0) ? string.Format("{0:F4}", (Convert.ToDouble(num) / 10000.0)).ToString().TrimEnd('0').PadLeft(8) + Lang.global_txtTenk : string.Empty;

        }

        private string Convert_10K(decimal? pvalue) {
            return ((decimal)new Amount10kConvertor().Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }

        public RelayCommand<Visual> TestPrintCommand {
            get {
                return new RelayCommand<Visual>(v => {
                    PrintDialog printDlg = new PrintDialog();
                    printDlg.PrintVisual(v, "Rolling Slip");
                });
            }
        }

        public RelayCommand PrintQRCodeCommand {
            get {
                return new RelayCommand(onPrintQRCodeCommand);
            }
        }

        private ICommand _PrintRollDtlLstCommand;
        public ICommand PrintRollDtlLstCommand {
            get {
                if (_PrintRollDtlLstCommand == null) {
                    _PrintRollDtlLstCommand = new RelayCommand(() => SetSlipMulti(RollingTranDtlData, false));
                }
                return _PrintRollDtlLstCommand;
            }
        }

        private ICommand _printDtlGrid;
        public ICommand printDtlGrid {
            get {
                if (_printDtlGrid == null) {
                    _printDtlGrid = new RelayCommand<object>((param) => SetSlip((GetRollTranDtlByTranNoResult)param));
                }
                return _printDtlGrid;
            }
        }

        private void CallFlow() {
            if (PageActionType == ActionType.INSERT && IsFlow) {
                Set_FlowPage(new FlowModel() {
                    bFunctionCd = FunctionCd,
                    bFlowCd = FlowCd,
                    bActionType = ActionType.EDIT,
                    pBPlayRefNo = ((Model.RollingModel)ParamIn).wBPlayRefNo,
                    pMustInset = true
                });
            }
        }

        private void SearchByRollingTranData() {
            String _ucAgentVM_AgentData_wAgentCodeIn = UcAgentVM.AgentData == null ? "" : UcAgentVM.AgentData.wAgentCodeIn;
            __pRecord = RollingTranData.Where(w => w.wAgentCodeIn == _ucAgentVM_AgentData_wAgentCodeIn && w.wCardCode == UcAgentVM.wCardCode).FirstOrDefault();
            if (__pRecord != null) {

                // signalR will change value, so keep it first
                GetCounterRollingRollTranResult _tmpselectedRollTran = selectedRollTran;

                if (selectedRollTran == null || __pRecord.wTranNo != selectedRollTran.wTranNo) {
                    // set agent data, can't select other combo
                    selectedRollTran = __pRecord;
                } else {
                    wOperateRefNo = _tmpselectedRollTran.wOperateRefNo;
                    wForeignRefNo = _tmpselectedRollTran.wForeignRefNo;
                    wBPlayRefNo = _tmpselectedRollTran.wBPlayRefNo;
                    _UcCompanyCurrVM.wCurrCode = _tmpselectedRollTran.wCurrCode;
                    wChipCode = _tmpselectedRollTran.wChipCode;
                    wPlayType = _tmpselectedRollTran.wPlayType;
                    wShowType = _tmpselectedRollTran.wShowType;
                    wIsLocalCapital = _tmpselectedRollTran.wIsLocalCapital ?? 'N';

                    wRollCombo = _tmpselectedRollTran.wChipCode + "|" + _tmpselectedRollTran.wCurrCode;
                    wSettleCurrCode = _tmpselectedRollTran.wSettleCurrCode;
                    ResetDetail();
                }

                IsEnablePlayType = false;
                IsEnableRollCombo = false;
                IsEnableSettleCurrCode = false;

                isEnableRef = false;
            } else {
                selectedRollTran = null;
                isEnableRef = true;
                IsEnablePlayType = true;
                IsEnableRollCombo = true;
                IsEnableSettleCurrCode = true;
                wShowType = (string.IsNullOrEmpty(wBPlayRefNo) ? "" : "B");

                if (ParamIn is Model.RollingModel) {
                    if (((Model.RollingModel)ParamIn).bFlowCd == "GroupMarker")
                        wShowType = "BG";
                }
                wOperateRefNo = "";
                wForeignRefNo = "";
                wBPlayRefNo = "";

                if (ParamIn is Model.RollingModel) {
                    //Assign Back BPlay RefNo & Chip
                    if (((Model.RollingModel)ParamIn).bFlowCd == "BPlay" || ((Model.RollingModel)ParamIn).bFlowCd == "TelebetB") {
                        wBPlayRefNo = ((Model.RollingModel)ParamIn).wBPlayRefNo;
                        wRollCombo = ((Model.RollingModel)ParamIn).wChipCode + "|" + ((Model.RollingModel)ParamIn).wCurrCode;
                    }
                }


                //if (RollingTranDtlData != null)
                //    Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal,
                //    (ThreadStart)delegate () {
                //        RollingTranDtlData.Clear();
                //    }
                //);

                if (RollingTranDtlData != null) {
                    __pTranNo = string.Empty;
                    RollingTranDtlData = new ObservableCollection<GetRollTranDtlByTranNoResult>();
                }
            }
        }

        private void RemarkEnterSave() {
            RaisePropertyChanged("wRemark");
            Run_Base_Command(CommandLst.SavePrintCommand);
        }

        private void PopupForeignItem() {
            string pRtnToken = "FOREIGNITEMVIEW";
            Messenger.Default.Register<Base.Model.PopupReturnMessage>(this, pRtnToken, m => {
                Messenger.Default.Unregister<Base.Model.PopupReturnMessage>(this, pRtnToken);

                if (m.pResult == PopupResultType.Success) {
                    wForeignRefNo = ((RollsMary.Share.Models.ModelBase)m.pResultModel).bData.ToString();
                }
            });
            if (UcAgentVM.AgentData != null) {
                CreatePopup(typeof(ForeignItemView), pRtnToken, new ModelBase() { bData = UcAgentVM.wAgentCodeIn }, true);
            }
        }

        private void ChangeSetType(string param) {
            if (param == "KEY") {
                wAmount = null;
                wSetType = true;
            } else {
                wSetType = false;
                wShareCreditAmount = null;
                wCashAmount = null;
                wCIOUAmount = null;
                wIOUAmount = null;
                wMTHINTAmount = null;
            }
        }


        private void ResetAgent() {
            UcAgentVM.Reset();
            selectedRollTran = null;
            UcAgentRollingInfoVM.wAgentCodeIn = string.Empty;
            //UcNationVM.StartAddressList = new AddressList {
            //    CountryCode = string.Empty,
            //    CityCode = string.Empty,
            //    CountyCode = string.Empty,
            //    ProvinceCode = string.Empty
            //};
            //UcNationVM.VisDetail = Visibility.Collapsed;

            UcNationVM.LoadNationData(string.Empty, string.Empty, string.Empty, string.Empty);
            wIsSkipNation = "N";

            if (RollingTranDtlData != null) {
                RollingTranDtlData = new ObservableCollection<GetRollTranDtlByTranNoResult>();
                __pTranNo = string.Empty;
            }
        }

        public void ResetDetail() {
            agentStaffName = "";
            wAmount = null;
            wShareCreditAmount = null;
            wCashAmount = null;
            wCIOUAmount = null;
            wIOUAmount = null;
            wMTHINTAmount = null;
            wRemark = "";
            wIsMthInterestRoll = 'N';
            wIsLocalCapital = 'N';
            wIsCustType = "N";
            wIOURefNo = "";
            //IsEnableRollCombo = false;
            if (IOURecordSelected != null) {
                IOURecordSelected = null;
                wIOURefNo = "";
                wIsMthInterestRoll = 'N';
            }
        }

        private void onPrintQRCodeCommand() {
            if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                var _str = UcAgentVM.AgentData.wAgentCode + "|" + UcAgentVM.wCardCode + "|" + UcAgentVM.AgentData.wCName;
                Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
                string _encryptedStr = _symCrpt.Encrypt(_str).Replace('=', ';');
                var _qrCode = Utils.StringToQRCode("``a" + Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z");

                if (selectedRollTran != null && selectedRollTran.wIsHiddenPlay == 'Y') {
                    BasePrintSlipWithQRCode("", _qrCode, selectedRollTran.wATARefNo, LoginInfo.wPrinterRolling);
                } else {
                    BasePrintSlipWithQRCode("", _qrCode, UcAgentVM.wAgentCode + " " + UcAgentVM.wCardCode, LoginInfo.wPrinterRolling);
                }
            }
        }

        public override void Run_AddCommand() {
            CreatePage(typeof(RollingCenterDtlView).Module.Name, typeof(RollingCenterDtlView).FullName, ViewModelCode.ROLLCENTERDTL, new ModelBase() { bActionType = ActionType.INSERT, bRowID = 0 }, ActionType.INSERT);
            base.Run_AddCommand();
        }


        private void OnEditRollingCentre(Object pRecord) {
            if (pRecord == null || !(pRecord is GetCounterRollingRollTranResult || pRecord is GetRollingCenterLstResult))
                return;

            if (string.IsNullOrEmpty(pRecord.GetType().GetProperty("wBatchGuid").GetValue(pRecord, null).ToString()))
                return;

            if (pRecord is GetCounterRollingRollTranResult) {
                CreatePage(typeof(RollingCenterDtlView).Module.Name, typeof(RollingCenterDtlView).FullName, ViewModelCode.ROLLCENTERDTL, new ModelBase() { bActionType = ActionType.EDIT, bAgentCodeIn = (pRecord as GetCounterRollingRollTranResult).wAgentCodeIn, bGuid = (pRecord as GetCounterRollingRollTranResult).wBatchGuid, bRefNo = (pRecord as GetCounterRollingRollTranResult).wATARefNo }, ActionType.EDIT);
            } else if (pRecord is GetRollingCenterLstResult) {
                CreatePage(typeof(RollingCenterDtlView).Module.Name, typeof(RollingCenterDtlView).FullName, ViewModelCode.ROLLCENTERDTL, new ModelBase() { bActionType = ActionType.EDIT, bAgentCodeIn = (pRecord as GetRollingCenterLstResult).wAgentCodeIn, bGuid = (pRecord as GetRollingCenterLstResult).wBatchGuid, bRefNo = (pRecord as GetRollingCenterLstResult).wRefNo }, ActionType.EDIT);
            }
        }

        private async void OnBPlayEdit_Data(Object pRecord) {
            try {
                IsBusy = true;
                GetCounterRollingRollTranResult rst = (GetCounterRollingRollTranResult)pRecord;

                if (!string.IsNullOrEmpty(rst.wBPlayRefNo)) {
                    GetBPlayTranDtlRp _u = await __repository.GetBPlayTranDtlAsync(new GetBPlayTranDtlRt() {
                        pAgentCodeIn = rst.wAgentCodeIn,
                        pStartDate = null,
                        pEndDate = null,
                        pGameSite = 0,
                        pBPlayTranRefNo = rst.wBPlayRefNo,
                        pSettleDate = null,
                        pStatusBPlay = null,
                        pRollTranYearMth = null,
                        pLineGrp = LoginInfo.wLineGrp,
                        pCageCodeIn = "",
                        bPageNum = 1,
                        bPageSize = 20
                    });

                    if (_u.wRecordCount > 0) {
                        GetBPlayTranDtlResult _bRst = new GetBPlayTranDtlResult();
                        _bRst = _u.wLst.FirstOrDefault();
                        CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL,
                            new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = _bRst.wRefNo, pCapitalType = _bRst.wCapitalType, pCapLimit = _bRst.wCapLimit ?? 'N', pBPlayRollSource = _bRst.wRollSource, bActionType = ActionType.EDIT, pRateType = _bRst.wRateType },
                            new BPlayModel() { bRowID = _bRst.RowID, bRefNo = _bRst.wRefNo, pBPlayTranRID = _bRst.wBPlayTranRID }, ActionType.EDIT);
                    }


                }
            } catch (Exception) {

            } finally {

                IsBusy = false;
            }

        }

        public void LogFatal(string pMsg) {
            string IsRollingNLog = SysInfo.GetLoginInfoSysParam("IS_ROLLING_NLOG", "");
            // Config not auto load when start
            NLog.LogManager.Configuration = new NLog.Config.XmlLoggingConfiguration(SysInfo.ApplicationPath + "NLog.config", true);
            NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();
            if (IsRollingNLog == "Y")
                _Log.Fatal(pMsg);
        }

        private async void LoadRollingCenter() {
            IsRCBusy = true;
            try {
                GetRollingCenterLstRt _rt = new GetRollingCenterLstRt() {
                    pAgentCodeIn = string.Empty,
                    pLocation = LoginInfo.wLocation,
                    pCompNo = LoginInfo.wCompNo,
                    pRefNo = string.Empty,
                    pRefTranNo = string.Empty,
                    pStartDate = DateTime.MinValue,
                    pEndDate = DateTime.MaxValue,
                    pStatus = 'O',
                    pShowOutStanding = 'Y',
                    pCurrCode = string.Empty,
                    pPageNum = UcPagerVM_RC.PageNum,
                    pPageSize = UcPagerVM_RC.PageSize
                };

                GetRollingCenterLstRp _rp = await __repository.GetRollingCenterLstAsync(_rt);
                if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                    GetRollingCenterLst = _rp.wLst.ToList();
                    TabItemForATATitle = string.Format(Lang.txtRollingCenterHasNoRollTran, GetRollingCenterLst.Select(q => q.wRecordCount).FirstOrDefault() ?? 0);
                    IsFlashRollingCentre = true;
                    UcPagerVM_RC.RecordCount = GetRollingCenterLst.Select(q => q.wRecordCount).FirstOrDefault() ?? 0;
                } else {
                    GetRollingCenterLst = null;
                    TabItemForATATitle = string.Format(Lang.txtRollingCenterHasNoRollTran, 0);
                    IsFlashRollingCentre = false;
                    UcPagerVM_RC.RecordCount = 0;
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsRCBusy = false;
            }
        }

        public void SendSMSAgentType() {
            string _contentChangeStr = "";
            _contentChangeStr += Environment.NewLine;
            bool isSendSMS = false;

            try {
                SMSAgentUpdateChangeModel _org = new SMSAgentUpdateChangeModel {
                    wAgentType = "",
                    wMarketLevelType = "",
                    wIsPatron = ' ',
                    wNationality = SysInfo.CountryDtlModel.Where(m => m.wCountryCode == UcAgentVM.AgentData.wNationality).Select(s => s.wCName).FirstOrDefault() ?? "",
                    wProvince = AgentExtResult.wProvinceDesc,
                    wCity = AgentExtResult.wCityDesc,
                    wCounty = AgentExtResult.wCountyDesc,
                    wNickName = "",
                    wMDBossPhoto = "",
                    wEmail = "",
                    wQQ = "",
                    wWeChat = "",
                    wWhatsApp = "",
                    wLINE = ""
                };


                SMSAgentUpdateChangeModel _new = new SMSAgentUpdateChangeModel {
                    wAgentType = "",
                    wMarketLevelType = "",
                    wIsPatron = ' ',
                    wNationality = SysInfo.CountryDtlModel.Where(m => m.wCountryCode == UcAgentVM.AgentData.wNationality).Select(s => s.wCName).FirstOrDefault() ?? "",
                    wProvince = UcNationVM.wProvinceName,
                    wCity = UcNationVM.wCityName,
                    wCounty = UcNationVM.wCountyName,
                    wNickName = "",
                    wMDBossPhoto = "",
                    wEmail = "",
                    wQQ = "",
                    wWeChat = "",
                    wWhatsApp = "",
                    wLINE = ""
                };

                _contentChangeStr += GetSMSAgentUpdateContentStr(_org, _new, ref isSendSMS);

                if (isSendSMS) {
                    List<SetSMSModel> smsModelList = new List<SetSMSModel>();

                    SetSMSModel _smsModel = new SetSMSModel();
                    _smsModel.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                    _smsModel.SMSType = SMSTemplateType.SMS_AGENTTYPE;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.RowID = UcAgentVM.AgentData.RowID ?? 0;

                    SMSAgentUpdateModel _smsTmp = new SMSAgentUpdateModel();
                    _smsTmp.wAgentCode = UcAgentVM.AgentData.wAgentCode;
                    _smsTmp.wAgentCName = UcAgentVM.AgentData.wCName;
                    _smsTmp.wAgentEName = UcAgentVM.AgentData.wEName;
                    //_smsTmp.wType = AgentDtlResult.wType;
                    _smsTmp.wChangedContent = _contentChangeStr;
                    _smsTmp.wCageCName = LoginInfo.wCageCName;
                    _smsTmp.wCageEName = LoginInfo.wCageEName;
                    _smsTmp.wCurDateTime = DateTime.UtcNow.AddHours(8);
                    _smsModel.pAgnetUpdateModel = _smsTmp;
                    _smsModel.pUpdBy = _CageUpdateBy ?? 0;

                    smsModelList.Add(_smsModel);
                    BaseSetSMS(smsModelList);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }

        }

        private async void LoadAgentProfileOverdueMarkerSet(string agentCodeIn) {
            IsCashInRolling = false;
            if (string.IsNullOrWhiteSpace(agentCodeIn)) {
                return;
            }
            if (!IsFlow) {
                var _rp = await __repository.GetAgentOverdueMarkerSummaryByAgentCodeIn(new GetAgentOverdueMarkerSummaryByAgentCodeInRt { pAgentCodeIn = agentCodeIn });
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Count() > 0) {
                        IsCashInRolling = (_rp.wLst[0].IsCashInRolling == "Y");
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }
        }

        private async void LoadAgentProfileConditionSet(string agentCodeIn) {
            IsBeforeMarkerNotify = false;
            if (string.IsNullOrWhiteSpace(agentCodeIn)) {
                return;
            }
            if (!IsFlow || ParamIn.bFlowCd == "BPlay") {
                var _rp = await __repository.GetAgentProfileConditionSetByAgentCodeIn(new GetAgentProfileConditionSetByAgentCodeInRt { pAgentCodeIn = agentCodeIn });
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Count() > 0) {
                        IsBeforeMarkerNotify = (_rp.wLst[0].IsBeforeMarkerNotify == "Y");
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }
        }

        private void PrintRollDtlLstBySection(object pRecord) {
            CollectionViewGroup _rtn = pRecord as CollectionViewGroup;
            ObservableCollection<GetRollTranDtlByTranNoResult> RollDtlLstBySection = new ObservableCollection<GetRollTranDtlByTranNoResult>();
            foreach (var item in _rtn.Items) {
                RollDtlLstBySection.Add(item as GetRollTranDtlByTranNoResult);
            }
            SetSlipMulti(RollDtlLstBySection, true);
        }

        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {


                SearchStr = "轉碼 - 帳房轉碼 - 中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.COUNTERROLLING, bType = "ShowNameColumn" }, ViewModelCode.COUNTERROLLING);

                SearchStr = "";

            }
        }

        #endregion
    }
}
