using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.Model;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Place.View.PopUp;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Place.ViewModel.PopUp {
    public class PopUpCustomerTravelMeetUpViewModel : Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            if (__UcDateVM_End != null) {
                __UcDateVM_End.Cleanup();
            }

            if (__UcDateVM_Start != null) {
                __UcDateVM_Start.Cleanup();
            }

            if (__MeetUpReasonCB != null) {
                __MeetUpReasonCB.Cleanup();
            }

            if (__ServiceChoiceCB != null) {
                __ServiceChoiceCB.Cleanup();
            }

            if (__SwitchedCommCB != null) {
                __SwitchedCommCB.Cleanup();

            }

            if (__AgentIdentityListVM != null) {
                __AgentIdentityListVM.Cleanup();
            }


            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopUpCustomerTravelMeetUpViewModel>(TypeKey);
        }

        #region private properties
        private Service.IPlaceRepository __repository;

        //public RelayCommand ShowFilterCommand { get; private set; }

        public RelayCommand MDTypeSelectedChangedCommand { get; private set; }




        #endregion

        public PopUpCustomerTravelMeetUpViewModel(IPlaceRepository pRepository) {
            __repository = pRepository;

            //ShowFilterCommand = new RelayCommand(ShowFilter);

            MDTypeSelectedChangedCommand = new RelayCommand(OnMDTypeChange);
        }


        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PLACEV2MEETUP;
            //ModuleTitle = Lang.typePLACE_NOTIFYAPPROVAL_Core;
            //TitleName = Lang.typePLACE_NOTIFYAPPROVAL_Core;
            base.Set_ViewModel();
        }

        private bool _IsShowCheckInList = false;
        public bool IsShowCheckInList {
            get { return _IsShowCheckInList; }
            set {
                Set(() => IsShowCheckInList, ref _IsShowCheckInList, value);
            }
        }

        private bool _IsShowTravelList = false;
        public bool IsShowTravelList {
            get { return _IsShowTravelList; }
            set {
                Set(() => IsShowTravelList, ref _IsShowTravelList, value);
            }
        }

        private bool _IsShowTravelEdit = false;
        public bool IsShowTravelEdit {
            get { return _IsShowTravelEdit; }
            set {
                Set(() => IsShowTravelEdit, ref _IsShowTravelEdit, value);
            }
        }

        private bool _IsShowStay = false;
        public bool IsShowStay {
            get { return _IsShowStay; }
            set {
                Set(() => IsShowStay, ref _IsShowStay, value);
            }
        }

        private bool _IsShowFollow = false;
        public bool IsShowFollow {
            get { return _IsShowFollow; }
            set {
                Set(() => IsShowFollow, ref _IsShowFollow, value);
            }
        }

        private List<GetAgentFollowMD_ByAgentCodeInResult> _GetAgentFollowMD_ByAgentCodeInLst;
        public List<GetAgentFollowMD_ByAgentCodeInResult> GetAgentFollowMD_ByAgentCodeInLst {
            get { return _GetAgentFollowMD_ByAgentCodeInLst; }
            set {
                Set(() => GetAgentFollowMD_ByAgentCodeInLst, ref _GetAgentFollowMD_ByAgentCodeInLst, value);
            }
        }



        private UcDateViewModel __UcDateVM_Start;
        public UcDateViewModel UcDateVM_Start {
            get {
                if (__UcDateVM_Start == null) {
                    __UcDateVM_Start = new UcDateViewModel();
                    __UcDateVM_Start.IsShowDate = true;
                    __UcDateVM_Start.IsShowYear = false;
                    __UcDateVM_Start.IsShowYearMth = false;
                    __UcDateVM_Start.IsShowTime = false;
                    __UcDateVM_Start.IsShowDateText = false;
                    __UcDateVM_Start.wDate = DateTime.UtcNow.AddHours(8);
                }
                return __UcDateVM_Start;
            }
        }

        private UcDateViewModel __UcDateVM_End;
        public UcDateViewModel UcDateVM_End {
            get {
                if (__UcDateVM_End == null) {
                    __UcDateVM_End = new UcDateViewModel();
                    __UcDateVM_End.IsShowDate = true;
                    __UcDateVM_End.IsShowYear = false;
                    __UcDateVM_End.IsShowYearMth = false;
                    __UcDateVM_End.IsShowTime = false;
                    __UcDateVM_End.IsShowDateText = false;
                    __UcDateVM_End.wDate = DateTime.UtcNow.AddHours(8);
                }
                return __UcDateVM_End;
            }
        }

        private UcListV2ViewModel __ServiceChoiceCB;
        public UcListV2ViewModel ServiceChoiceCB {
            get {
                if (__ServiceChoiceCB == null) {


                    __ServiceChoiceCB = new UcListV2ViewModel() {
                        ItemList = Share.Global.OptionLst.ServiceChoiceOptLst.Options,
                        ShowType = UcListShowType.ComboCheckBox,
                        ItemListName = Lang.txtMeepUpChoice,

                        SelectionMode = System.Windows.Controls.SelectionMode.Multiple
                    };

                    // __ServiceChoiceCB.SelectedItem = __ServiceChoiceCB.ItemList[0];
                }

                return __ServiceChoiceCB;

            }
            //set { Set(() => ServiceChoiceCB, ref __ServiceChoiceCB, value); }
        }



        private UcListV2ViewModel __MeetUpReasonCB;
        public UcListV2ViewModel MeetUpReasonCB {
            get {
                if (__MeetUpReasonCB == null) {
                    __MeetUpReasonCB = new UcListV2ViewModel() {
                        ItemList = Share.Global.OptionLst.MeetUpReasonOptLst.Options,
                        ShowType = UcListShowType.ComboCheckBox,
                        ItemListName = Lang.txtVisitReasonChoice,
                        SelectionMode = System.Windows.Controls.SelectionMode.Multiple
                    };

                    // __ServiceChoiceCB.SelectedItem = __ServiceChoiceCB.ItemList[0];
                }
                if (__MeetUpReasonCB != null) {
                    __MeetUpReasonCB.PropertyChanged -= __MeetUpReasonCB_PropertyChanged;
                    __MeetUpReasonCB.PropertyChanged += __MeetUpReasonCB_PropertyChanged;
                }

                return __MeetUpReasonCB;

            }
            //set { Set(() => ServiceChoiceCB, ref __ServiceChoiceCB, value); }
        }

        private void __MeetUpReasonCB_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedItem":
                    if (sender != null && sender is UcListV2ViewModel) {
                        UcListV2ViewModel _m = (UcListV2ViewModel)sender;
                        __MeetUpReasonCB.SelectItemStr = __MeetUpReasonCB.SelectItemStr + "\n" + _m.SelectedItem;

                    }
                    break;
                default:
                    break;
            }
        }



        private UcListV2ViewModel __SwitchedCommCB;
        public UcListV2ViewModel SwitchedCommCB {
            get {
                if (__SwitchedCommCB == null) {


                    __SwitchedCommCB = new UcListV2ViewModel() {
                        ItemList = Share.Global.OptionLst.SwitchedCommOptLst.Options,
                        ShowType = UcListShowType.ComboCheckBox,
                        ItemListName = Lang.txSwapContactMethod,

                        SelectionMode = System.Windows.Controls.SelectionMode.Multiple
                    };

                    // __ServiceChoiceCB.SelectedItem = __ServiceChoiceCB.ItemList[0];
                }

                if (__SwitchedCommCB != null) {

                }

                return __SwitchedCommCB;

            }
            //set { Set(() => ServiceChoiceCB, ref __ServiceChoiceCB, value); }
        }



        private UcListViewModel __AgentIdentityListVM;
        public UcListViewModel AgentIdentityListVM {
            get {
                if (__AgentIdentityListVM == null) {


                    __AgentIdentityListVM = new UcListViewModel() {
                        ItemList = Share.Global.OptionLst.PlaceIdentityOptLst.Options,
                        ShowType = UcListShowType.ComboBox,
                        IsShowText = false

                    };

                    // __ServiceChoiceCB.SelectedItem = __ServiceChoiceCB.ItemList[0];
                }


                return __AgentIdentityListVM;

            }
            //set { Set(() => ServiceChoiceCB, ref __ServiceChoiceCB, value); }
        }

        //private UcListViewModel __ReferralFollowListVM;
        //public UcListViewModel ReferralFollowListVM {
        //    get {
        //        if (__ReferralFollowListVM == null) {


        //            __ReferralFollowListVM = new UcListViewModel() {
        //                ItemList = Share.Global.OptionLst.ReferralFollowOptLst.Options,
        //                ShowType = UcListShowType.ComboBox,
        //                IsShowText = false

        //            };

        //            // __ServiceChoiceCB.SelectedItem = __ServiceChoiceCB.ItemList[0];
        //        }

        //        return __ReferralFollowListVM;

        //    }
        //    //set { Set(() => ServiceChoiceCB, ref __ServiceChoiceCB, value); }
        //}



        private List<GetRollTranInForPlaceByCageV2Result> _GetRollTranInForPlaceByCageV2Data;
        public List<GetRollTranInForPlaceByCageV2Result> GetRollTranInForPlaceByCageV2Data {
            get { return _GetRollTranInForPlaceByCageV2Data; }
            set {
                Set(() => GetRollTranInForPlaceByCageV2Data, ref _GetRollTranInForPlaceByCageV2Data, value);
            }
        }


        //private List<GetAgentTripDtlByTranResult> _GetAgentTripDtlByTranData;
        //public List<GetAgentTripDtlByTranResult> GetAgentTripDtlByTranData {
        //    get { return _GetAgentTripDtlByTranData; }
        //    set {
        //        Set(() => GetAgentTripDtlByTranData, ref _GetAgentTripDtlByTranData, value);
        //    }
        //}

        private List<GetAgentTripListByRollInTimeResult> _GetAgentTripListByRollInTimeData;
        public List<GetAgentTripListByRollInTimeResult> GetAgentTripListByRollInTimeData {
            get { return _GetAgentTripListByRollInTimeData; }
            set {
                Set(() => GetAgentTripListByRollInTimeData, ref _GetAgentTripListByRollInTimeData, value);
            }
        }

        private GetAgent_ByKeyResult _agentDtlResult;

        public GetAgent_ByKeyResult AgentDtlResult {
            get {
                return _agentDtlResult;
            }
            set {
                Set(() => AgentDtlResult, ref _agentDtlResult, value);
            }
        }

        //private GetAgentTripListByRollInTimeResult _AgentTripDtlSelectedData;
        //public GetAgentTripListByRollInTimeResult AgentTripDtlSelectedData {
        //    get { return _AgentTripDtlSelectedData; }
        //    set {
        //        Set(() => AgentTripDtlSelectedData, ref _AgentTripDtlSelectedData, value);
        //    }
        //}

        private GetAgentTripDtlByTranResult _CurAgentTripDtlByTranData;
        public GetAgentTripDtlByTranResult CurAgentTripDtlByTranData {
            get { return _CurAgentTripDtlByTranData; }
            set {
                if ((_CurAgentTripDtlByTranData == null || (value != null && _CurAgentTripDtlByTranData.wTripRid != value.wTripRid)) && GetAgentTripListByRollInTimeData != null) {
                    GetAgentTripListByRollInTimeData.Where(s => s.wIsSelected == "Y").ToList().ForEach(s => s.wIsSelected = "N");
                    var _select = GetAgentTripListByRollInTimeData.Where(s => s.RowID == value.wTripRid).FirstOrDefault();
                    if (_select != null) {
                        _select.wIsSelected = "Y";
                    }
                }
                Set(() => CurAgentTripDtlByTranData, ref _CurAgentTripDtlByTranData, value);
            }
        }

        private string _wAgentDisplay;
        public string wAgentDisplay {
            get { return _wAgentDisplay; }
            set {
                Set(() => wAgentDisplay, ref _wAgentDisplay, value);
            }
        }

        private int _wMthRollCount;
        public int wMthRollCount {
            get { return _wMthRollCount; }
            set {
                Set(() => wMthRollCount, ref _wMthRollCount, value);
            }
        }

        private string _ReferralFollowKey;
        public string ReferralFollowKey {
            get { return _ReferralFollowKey; }
            set {
                Set(() => ReferralFollowKey, ref _ReferralFollowKey, value);
            }
        }

        private string _AuthIdentityKey;
        public string AuthIdentityKey {
            get { return _AuthIdentityKey; }
            set {
                Set(() => AuthIdentityKey, ref _AuthIdentityKey, value);

                switch (_AuthIdentityKey) {
                    case "AGENT":
                        LoadMAgent(ParamIn.bType == "POKER" ? ParamIn.bAgentCodeIn : curGetRollTranInForPlaceByCageV2.wAgentCodeIn);

                        OnMDTypeChange();
                        break;
                    case "MDBOSS":
                        LoadAuth();
                        OnMDTypeChange();
                        break;
                    default:
                        OnMDTypeChange();
                        break;
                }
            }
        }

        private bool _IsNickNameEnabled = false;

        public bool IsNickNameEnabled {
            get { return _IsNickNameEnabled; }
            set {
                Set(() => IsNickNameEnabled, ref _IsNickNameEnabled, value);
            }
        }

        private bool _serviceTouchInvisible = false;

        public bool serviceTouchInvisible {
            get { return _serviceTouchInvisible; }
            set {
                Set(() => serviceTouchInvisible, ref _serviceTouchInvisible, value);
            }
        }



        private bool _IsEnableFollowContactRemark = false;

        public bool IsEnableFollowContactRemark {
            get { return _IsEnableFollowContactRemark; }
            set {
                Set(() => IsEnableFollowContactRemark, ref _IsEnableFollowContactRemark, value);
            }
        }

        private bool _CommunicationVisible = true;

        public bool CommunicationVisible {
            get { return _CommunicationVisible; }
            set {
                Set(() => CommunicationVisible, ref _CommunicationVisible, value);
            }
        }

        private bool _CommunicationInvisible = false;

        public bool CommunicationInvisible {
            get { return _CommunicationInvisible; }
            set {
                Set(() => CommunicationInvisible, ref _CommunicationInvisible, value);
            }
        }



        private bool _serviceTouchVisible = true;

        public bool serviceTouchVisible {
            get { return _serviceTouchVisible; }
            set {
                Set(() => serviceTouchVisible, ref _serviceTouchVisible, value);
            }
        }

        private bool _isMeetUpAgentTypeEnalbed = false;

        public bool isMeetUpAgentTypeEnalbed {
            get { return _isMeetUpAgentTypeEnalbed; }
            set {
                Set(() => isMeetUpAgentTypeEnalbed, ref _isMeetUpAgentTypeEnalbed, value);
            }
        }


        private string _OrgNickName = "";

        //private string _wAgentNickName;
        //public string wAgentNickName {
        //    get { return _wAgentNickName; }
        //    set {
        //        Set(() => wAgentNickName, ref _wAgentNickName, value);
        //    }
        //}


        private string _MeetUpAgentTypeKey;
        public string MeetUpAgentTypeKey {
            get { return _MeetUpAgentTypeKey; }
            set {
                Set(() => MeetUpAgentTypeKey, ref _MeetUpAgentTypeKey, value);
            }
        }

        private string _OrgMeetUpAgentTypeKey;
        public string OrgMeetUpAgentTypeKey {
            get { return _OrgMeetUpAgentTypeKey; }
            set {
                Set(() => OrgMeetUpAgentTypeKey, ref _OrgMeetUpAgentTypeKey, value);
            }
        }

        private string _SelectedMDType = "A";
        public string SelectedMDType {
            get { return _SelectedMDType; }
            set {
                Set(() => SelectedMDType, ref _SelectedMDType, value);
            }
        }

        private string _MeetUpReasonCBStr;
        public string MeetUpReasonCBStr {
            get { return _MeetUpReasonCBStr; }
            set {
                Set(() => MeetUpReasonCBStr, ref _MeetUpReasonCBStr, value);
            }
        }
        private string _SwitchedCommStr;
        public string SwitchedCommStr {
            get { return _SwitchedCommStr; }
            set {
                Set(() => SwitchedCommStr, ref _SwitchedCommStr, value);
            }
        }

        private string _ServiceChoiceStr;
        public string ServiceChoiceStr {
            get { return _ServiceChoiceStr; }
            set {
                Set(() => ServiceChoiceStr, ref _ServiceChoiceStr, value);
            }
        }

        private string _wTripTitle;
        public string wTripTitle {
            get { return _wTripTitle; }
            set {
                Set(() => wTripTitle, ref _wTripTitle, value);
            }
        }

        private int _wTripDay;
        public int wTripDay {
            get { return _wTripDay; }
            set {
                Set(() => wTripDay, ref _wTripDay, value);
            }
        }

        private DateTime _wStartDateTime;
        public DateTime wStartDateTime {
            get { return _wStartDateTime; }
            set {
                Set(() => wStartDateTime, ref _wStartDateTime, value);
            }
        }

        private DateTime _wEndDateTime;
        public DateTime wEndDateTime {
            get { return _wEndDateTime; }
            set {
                Set(() => wEndDateTime, ref _wEndDateTime, value);
            }
        }

        private string _wType;
        public string wType {
            get { return _wType; }
            set {
                Set(() => wType, ref _wType, value);
            }
        }


        private ICommand _AddTravelCommand;

        public ICommand AddTravelCommand {
            get {
                if (_AddTravelCommand == null) {
                    _AddTravelCommand = new RelayCommand(OnAddTravelCommand);
                }
                return _AddTravelCommand;
            }
        }


        private ICommand _SaveTravelCommand;

        public ICommand SaveTravelCommand {
            get {
                if (_SaveTravelCommand == null) {
                    _SaveTravelCommand = new RelayCommand(OnSaveTravelCommand);
                }
                return _SaveTravelCommand;
            }
        }

        private ICommand _SaveMDContactCommand;

        public ICommand SaveMDContactCommand {
            get {
                if (_SaveMDContactCommand == null) {
                    _SaveMDContactCommand = new RelayCommand(OnSaveMDContactCommand);
                }
                return _SaveMDContactCommand;
            }
        }

        private RelayCommand<object> _AgentTripDtl_SelectionChangedCommand;

        public RelayCommand<object> AgentTripDtl_SelectionChangedCommand {
            get {
                if (_AgentTripDtl_SelectionChangedCommand == null) {
                    _AgentTripDtl_SelectionChangedCommand = new RelayCommand<object>((param) => OnAgentTripDtlChangedCommand(param));
                }
                return _AgentTripDtl_SelectionChangedCommand;
            }
        }

        private GetRollTranInForPlaceByCageV2Result _curGetRollTranInForPlaceByCageV2;
        public GetRollTranInForPlaceByCageV2Result curGetRollTranInForPlaceByCageV2 {
            get { return _curGetRollTranInForPlaceByCageV2; }
            set {
                Set(() => curGetRollTranInForPlaceByCageV2, ref _curGetRollTranInForPlaceByCageV2, value);
            }
        }


        private GetCustWinLossTranByCompV2Result _curGetCustWinLossTranByCompV2;
        public GetCustWinLossTranByCompV2Result curGetCustWinLossTranByCompV2 {
            get { return _curGetCustWinLossTranByCompV2; }
            set {
                Set(() => curGetCustWinLossTranByCompV2, ref _curGetCustWinLossTranByCompV2, value);
            }
        }


        private ObservableCollection<Option> _MDTypeLst;

        public ObservableCollection<Option> MDTypeLst {
            get {
                if (_MDTypeLst == null) {
                    _MDTypeLst = new ObservableCollection<Option>(Share.Global.OptionLst.PlaceMDTypeLst.Options);

                }
                return _MDTypeLst;
            }
        }

        private ObservableCollection<GetMDContactNotesDtlLstResult> __MDContactNotesDtlLst;
        public ObservableCollection<GetMDContactNotesDtlLstResult> MDContactNotesDtlLst {
            get { return __MDContactNotesDtlLst; }
            set { Set(() => MDContactNotesDtlLst, ref __MDContactNotesDtlLst, value); }
        }

        private GetMDContactNotesByRollTranNoResult __MDContactNotesData;
        public GetMDContactNotesByRollTranNoResult MDContactNotesData {
            get { return __MDContactNotesData; }
            set { Set(() => MDContactNotesData, ref __MDContactNotesData, value); }
        }


        private ObservableCollection<GetMDContactNotesAgentTypeRatioResult> __agentTypeRatioList = new ObservableCollection<GetMDContactNotesAgentTypeRatioResult>();
        public ObservableCollection<GetMDContactNotesAgentTypeRatioResult> AgentTypeRatioList {
            get { return __agentTypeRatioList; }
            set {
                Set(() => AgentTypeRatioList, ref __agentTypeRatioList, value);
            }
        }

        private int __wAgentCountRatio = 0;

        public int wAgentCountRatio {
            get { return __wAgentCountRatio; }
            set {
                Set(() => wAgentCountRatio, ref __wAgentCountRatio, value);
            }
        }

        private int __wGamblersCountRatio = 0;

        public int wGamblersCountRatio {
            get { return __wGamblersCountRatio; }
            set {
                Set(() => wGamblersCountRatio, ref __wGamblersCountRatio, value);
            }
        }

        //private int __wAgentCapitalRatio = 0;

        //public int wAgentCapitalRatio {
        //    get { return __wAgentCapitalRatio; }
        //    set {
        //        Set(() => wAgentCapitalRatio, ref __wAgentCapitalRatio, value);
        //    }
        //}

        //private int __wGamblersCapitalRatio = 0;

        //public int wGamblersCapitalRatio {
        //    get { return __wGamblersCapitalRatio; }
        //    set {
        //        Set(() => wGamblersCapitalRatio, ref __wGamblersCapitalRatio, value);
        //    }
        //}

        private string __wRatioStr = "";

        public string wRatioStr {
            get { return __wRatioStr; }
            set {
                Set(() => wRatioStr, ref __wRatioStr, value);
            }
        }
        private GetAgentTripListByRollInTimeRt _curGetAgentTripListByRollInTimeRt;
        public GetAgentTripListByRollInTimeRt curGetAgentTripListByRollInTimeRt {
            get { return _curGetAgentTripListByRollInTimeRt; }
            set { Set(() => curGetAgentTripListByRollInTimeRt, ref _curGetAgentTripListByRollInTimeRt, value); }

        }


        public override void Preload() {

            if (ParamIn.bData is GetRollTranInForPlaceByCageV2Result) {

                IsShowCheckInList = true;
                IsShowTravelEdit = true;

                GetRollTranInForPlaceByCageV2Data = new List<GetRollTranInForPlaceByCageV2Result>();

                curGetRollTranInForPlaceByCageV2 = (GetRollTranInForPlaceByCageV2Result)ParamIn.bData;

                wAgentDisplay = curGetRollTranInForPlaceByCageV2.wAgentCode_Display + " " + curGetRollTranInForPlaceByCageV2.wCName + " (" + curGetRollTranInForPlaceByCageV2.wNickName + ")";
                //wNickName = curGetRollTranInForPlaceByCageV2.wNickName;
                wMthRollCount = curGetRollTranInForPlaceByCageV2.wMthRollCount ?? 0;
                GetRollTranInForPlaceByCageV2Data.Add(curGetRollTranInForPlaceByCageV2);


                LoadMDContactNotes(new GetMDContactNotesByRollTranNoRt() {
                    pRollTranNo = curGetRollTranInForPlaceByCageV2.wTranNo
                });

                AgentDtlResult = new GetAgent_ByKeyResult();
                //LoadMAgent(curGetRollTranInForPlaceByCageV2.wAgentCodeIn);

                Load_AgentTypeRatio(curGetRollTranInForPlaceByCageV2.wAgentCodeIn);

                LoadMDFollowList(curGetRollTranInForPlaceByCageV2.wAgentCodeIn);

                FunctionCd = ViewModelCode.PLACEV2MEETUP;

            } else if (ParamIn.bData is GetCustWinLossTranByCompV2Result) {

                IsShowTravelList = true;
                curGetCustWinLossTranByCompV2 = (GetCustWinLossTranByCompV2Result)ParamIn.bData;

                LoadMDAgentType(curGetCustWinLossTranByCompV2.RowID);
                //MeetUpAgentTypeKey = curGetCustWinLossTranByCompV2.wMDAgentType;
                curGetAgentTripListByRollInTimeRt = new GetAgentTripListByRollInTimeRt {
                    pAgentCodeIn = curGetCustWinLossTranByCompV2.wAgentCodeIn,
                    pCompNo = curGetCustWinLossTranByCompV2.wCompNo,
                    pRollInTime = curGetCustWinLossTranByCompV2.wFirstRealStartTime,
                    pRollTranRowID = curGetCustWinLossTranByCompV2.RowID


                };
                LoadTravelList(curGetAgentTripListByRollInTimeRt);

                LoadTravel(new GetAgentTripDtlByTranRt {
                    pTranNo = curGetCustWinLossTranByCompV2.wRollTranNo,
                    pCustWinLossTranRowID = curGetCustWinLossTranByCompV2.RowID
                });

                FunctionCd = ViewModelCode.PLACEV2TRAVEL;

            } else if (ParamIn.bType == "POKER") {
                IsShowCheckInList = false;
                IsShowTravelEdit = true;

                LoadMDContactNotesByRefID(ParamIn.bRowID, ParamIn.bRefTable);

                AgentDtlResult = new GetAgent_ByKeyResult();
                LoadMAgent(ParamIn.bAgentCodeIn);

                //   Load_AgentTypeRatio(ParamIn.bAgentCodeIn);

                //   LoadMDFollowList(ParamIn.bAgentCodeIn);

                FunctionCd = ViewModelCode.PLACEV2MEETUP;

            }
            base.Set_ViewModel();
            base.Preload();
        }

        private async void LoadTravelList(GetAgentTripListByRollInTimeRt _rt) {

            try {

                GetAgentTripListByRollInTimeRp _u = await __repository.GetAgentTripListByRollInTime(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        GetAgentTripListByRollInTimeData = _u.wLst.ToList();

                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            }
        }

        private async void LoadMDAgentType(long pRowID) {

            try {

                GetCustWinLossTran_MDAgentTypeRp _u = await __repository.GetCustWinLossTran_MDAgentType(pRowID);
                if (_u.msg == "OK") {
                    if (_u.wData != null) {

                        MeetUpAgentTypeKey = _u.wData.wMDAgentType;

                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            }
        }


        private async void LoadTravel(GetAgentTripDtlByTranRt _rt) {
            try {

                GetAgentTripDtlByTranRp _u = await __repository.GetAgentTripDtlByTranAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        CurAgentTripDtlByTranData = _u.wLst.FirstOrDefault();

                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            }
        }


        private async void LoadMDContactNotesDtl(GetMDContactNotesDtlLstRt _rt) {
            try {
                if (MDContactNotesDtlLst != null) {
                    MDContactNotesDtlLst.Clear();
                }


                GetMDContactNotesDtlLstRp _u = await __repository.GetMDContactNotesDtlLstAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        MDContactNotesDtlLst = new ObservableCollection<GetMDContactNotesDtlLstResult>(_u.wLst);

                        foreach (var item in MeetUpReasonCB.ItemList) {
                            item.IsSelected = false;
                            if (_u.wLst.Any(x => x.wOption == item.Key && x.wValue == "Y")) {
                                item.IsSelected = true;
                            }
                        }

                        if (MeetUpReasonCB.ItemList.Where(x => x.IsSelected == true).Any()) {

                            MeetUpReasonCB.SelectItemStr = SetMeetUpReasonCBStr();
                            this.MeetUpReasonCBStr = MeetUpReasonCB.SelectItemStr;
                        }

                        foreach (var item in ServiceChoiceCB.ItemList) {
                            item.IsSelected = false;
                            if (_u.wLst.Any(x => x.wOption == item.Key && x.wValue == "Y")) {
                                item.IsSelected = true;
                            }
                        }

                        if (ServiceChoiceCB.ItemList.Where(x => x.IsSelected == true).Any()) {

                            ServiceChoiceCB.SelectItemStr = SetServiceChoiceStr();
                            this.ServiceChoiceStr = ServiceChoiceCB.SelectItemStr;
                        }

                        foreach (var item in SwitchedCommCB.ItemList) {
                            item.IsSelected = false;
                            if (_u.wLst.Any(x => x.wOption == item.Key && x.wValue == "Y")) {
                                item.IsSelected = true;

                            }
                        }

                        if (SwitchedCommCB.ItemList.Where(x => x.IsSelected == true).Any()) {

                            SwitchedCommCB.SelectItemStr = SetSwitchedCommStr();
                            this.SwitchedCommStr = SwitchedCommCB.SelectItemStr;
                        }

                        ReferralFollowKey = "";
                        if (_u.wLst.Any(x => x.wCategory == "MD_TRANFOLLOW" && x.wValue == "Y")) {
                            ReferralFollowKey = _u.wLst.Where(x => x.wCategory == "MD_TRANFOLLOW" && x.wValue == "Y").FirstOrDefault().wOption;
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
                OnMDTypeChange();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            }
        }

        private async void LoadMDContactNotes(GetMDContactNotesByRollTranNoRt _rt) {

            try {
                MDContactNotesData = new GetMDContactNotesByRollTranNoResult();
                GetMDContactNotesByRollTranNoRp _u = await __repository.GetMDContactNotesByRollTranNo(_rt);
                if (_u.msg == "OK") {
                    AuthIdentityKey = "";

                    if (_u.wRecordCount > 0) {
                        MDContactNotesData = _u.wLst.FirstOrDefault();
                        AuthIdentityKey = MDContactNotesData.wAuthIdentity;
                        MeetUpAgentTypeKey = MDContactNotesData.wMDAgentType;
                    }
                    LoadMDContactNotesDtl(new GetMDContactNotesDtlLstRt {

                        pRefRowID = MDContactNotesData.RowID
                    });
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            }
        }

        private async void LoadMDContactNotesByRefID(long RefRID, string RefTable) {

            try {
                MDContactNotesData = new GetMDContactNotesByRollTranNoResult();
                GetMDContactNotesByRefRIDRt _rt = new GetMDContactNotesByRefRIDRt() {
                    pRefRID = RefRID,
                    pRefTable = RefTable
                };
                GetMDContactNotesByRefRIDRp _u = await __repository.GetMDContactNotesByRefRID(_rt);
                if (_u.msg == "OK") {
                    AuthIdentityKey = "";

                    if (_u.wRecordCount > 0) {
                        MDContactNotesData = new GetMDContactNotesByRollTranNoResult() {
                            RowID = _u.wLst.FirstOrDefault().RowID,
                            wRollTranNo = _u.wLst.FirstOrDefault().wRollTranNo,
                            wAgentType = _u.wLst.FirstOrDefault().wAgentType,
                            wContactRemark = _u.wLst.FirstOrDefault().wContactRemark,
                            wOnSiteContactBy = _u.wLst.FirstOrDefault().wOnSiteContactBy,
                            wOnSiteContactByCName = _u.wLst.FirstOrDefault().wOnSiteContactByCName,
                            wFollowBy = _u.wLst.FirstOrDefault().wFollowBy,
                            wFollowByCName = _u.wLst.FirstOrDefault().wFollowByCName,
                            wUpdBy = _u.wLst.FirstOrDefault().wUpdBy,
                            wUpdByCName = _u.wLst.FirstOrDefault().wUpdByCName,
                            wUpdDt = _u.wLst.FirstOrDefault().wUpdDt,
                            wOnSiteRemark = _u.wLst.FirstOrDefault().wOnSiteRemark,
                            wAuthIdentity = _u.wLst.FirstOrDefault().wAuthIdentity,
                            wMDAgentType = _u.wLst.FirstOrDefault().wMDAgentType

                        };

                        AuthIdentityKey = MDContactNotesData.wAuthIdentity;
                        MeetUpAgentTypeKey = MDContactNotesData.wMDAgentType;
                    }
                    LoadMDContactNotesDtl(new GetMDContactNotesDtlLstRt {

                        pRefRowID = MDContactNotesData.RowID
                    });
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            }
        }


        public async void LoadMAgent(string AgentCodeIn) {
            GetAgent_ByKeyRp _rp = await __repository.GetAgent_ByKey(null, AgentCodeIn);

            if (_rp != null) {
                if (_rp.msg == "OK" && _rp.wResult != null) {
                    AgentDtlResult = _rp.wResult;
                    _OrgNickName = AgentDtlResult.wNickName;
                } else {
                    AgentDtlResult = new GetAgent_ByKeyResult();
                    if (AuthIdentityKey == "MDBOSS") {
                        ShowMessage(DialogType.Error, Lang.Msg_NoMDBoss);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgNoRecord);
                    }
                }
            }
        }

        private void AddTravel() {
            bool rtnResult = false;

            rtnResult = CreatePopupCustom(typeof(PopUpCustomerAddTravelView), this.FunctionCd,
                new NewCustomerTravelModel() {
                    pAgentCodeIn = curGetCustWinLossTranByCompV2.wAgentCodeIn,
                    pAgentDisplay = wAgentDisplay,
                    pCageCodeIn = curGetCustWinLossTranByCompV2.wCageCodeIn,
                    pCompNo = curGetCustWinLossTranByCompV2.wCompNo,
                    pRowTranRid = curGetCustWinLossTranByCompV2.RowID,
                    pTranNo = curGetCustWinLossTranByCompV2.wRollTranNo,
                    pStartTime = curGetCustWinLossTranByCompV2.wFirstRealStartTime,
                    // pEndTime = curGetCustWinLossTranByCompV2.wEndTime,
                    pLocationGrp = curGetCustWinLossTranByCompV2.wCompLocationGrp


                },
                false, ActionType.NONE, true, true, false, ScrollBarVisibility.Auto, Lang.txtAddNewCustomerTravel);
            if (rtnResult)
                LoadTravelList(curGetAgentTripListByRollInTimeRt);
            //   base.Run_CloseCommand(PopupResultType.Success);


        }

        private void OnMDTypeChange() {

            if (_AuthIdentityKey == "CLIENT") {

                serviceTouchVisible = false;
                serviceTouchInvisible = true;
                CommunicationInvisible = true;
                CommunicationVisible = false;
                IsNickNameEnabled = false;
                isMeetUpAgentTypeEnalbed = false;
                IsShowFollow = true;
                IsShowStay = false;
                IsEnableFollowContactRemark = false;

            } else if (SelectedMDType == "A") {
                IsShowStay = true;
                IsShowFollow = false;
                IsEnableFollowContactRemark = false;
                serviceTouchVisible = true;
                serviceTouchInvisible = false;
                CommunicationInvisible = false;
                CommunicationVisible = true;
                if (_AuthIdentityKey == "AGENT" || _AuthIdentityKey == "MDBOSS") {
                    IsNickNameEnabled = true;

                } else {
                    IsNickNameEnabled = false;
                }
                isMeetUpAgentTypeEnalbed = true;
                SwitchedCommStr = string.Empty;
            } else {
                IsShowStay = false;
                IsShowFollow = true;
                IsEnableFollowContactRemark = true;
                serviceTouchVisible = true;
                serviceTouchInvisible = false;
                CommunicationInvisible = false;
                CommunicationVisible = true;
                if (_AuthIdentityKey == "AGENT" || _AuthIdentityKey == "MDBOSS") {
                    IsNickNameEnabled = true;

                } else {
                    IsNickNameEnabled = false;
                }
                isMeetUpAgentTypeEnalbed = true;
                MeetUpReasonCBStr = string.Empty;

            }

            this.MeetUpReasonCBStr = SetMeetUpReasonCBStr();
            this.SwitchedCommStr = SetSwitchedCommStr();
            this.ServiceChoiceStr = SetServiceChoiceStr();
            MeetUpReasonCB.IsPopupComboCheckBoxList = false;
            ServiceChoiceCB.IsPopupComboCheckBoxList = false;
            ServiceChoiceCB.IsPopupComboCheckBoxList = false;
        }

        private async void SaveTravel(string pActionType) {

            try {
                IsBusy = true;
                if (pActionType == "SAVETRAVEL") {
                    if (string.IsNullOrEmpty(MeetUpAgentTypeKey)) {
                        ShowMessage(DialogType.Warning, Lang.statusPlsSelect + Lang.txtMeetUpAgentType);
                        return;
                    }
                }

                List<MDTravelMeetUpModel> _tripLst = new List<MDTravelMeetUpModel>() {
                   new MDTravelMeetUpModel() {
                       wAgentCodeIn=curGetCustWinLossTranByCompV2.wAgentCodeIn,
                       wTripRid=CurAgentTripDtlByTranData.wTripRid??0,
                       wLineGrp=curGetCustWinLossTranByCompV2.wLineGrp,
                       wCompNo=curGetCustWinLossTranByCompV2.wCompNo,
                       wStartDateTime=CurAgentTripDtlByTranData.wStartDateTime,
                       wEndDateTime=CurAgentTripDtlByTranData.wEndDateTime,
                       wUpdBy=LoginInfo.wUserRid??0,
                       RowID =curGetCustWinLossTranByCompV2.RowID,
                       wMDAgentType = pActionType == "SAVETRAVEL" ? MeetUpAgentTypeKey : OrgMeetUpAgentTypeKey
                       //wMDAgentType = MeetUpAgentTypeKey
                   }

                };
                SetProcessWinLoss_MDTravelMeetUpRt _rt = new SetProcessWinLoss_MDTravelMeetUpRt() {
                    pLst = _tripLst.ToArray(),
                    bActionType = 'U',
                    bMainCompNo = LoginInfo.wCompNo,
                    bNonceToken = null
                };
                SetBaseRp _u = await __repository.SetProcessWinLoss_MDTravelMeetUp(_rt);
                if (_u.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    //PopupClose(true);
                    Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
                Run_CloseCommand(PopupResultType.Success);


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveMDContact(char? pIsValid) {



            GetMDContactNotesLstResult _model = new GetMDContactNotesLstResult();
            var _IsEditByMDFollow = 'N';
            if (curGetRollTranInForPlaceByCageV2 != null || ParamIn.bType == "POKER") {
                _model.RowID = MDContactNotesData == null ? 0 : MDContactNotesData.RowID;
                _model.wMDContactRID = MDContactNotesData == null ? 0 : MDContactNotesData.RowID;
                _model.wMDUpdBy = this.UpdateUserRid ?? 0;
                _model.wAgentType = ParamIn.bType == "POKER" ? AgentDtlResult.wAgentType : curGetRollTranInForPlaceByCageV2.wAgentType;
                _model.wFieldIdentity = string.Empty;
                _model.wAuthIdentity = AuthIdentityKey;
                _model.wContactRemark = MDContactNotesData.wContactRemark ?? string.Empty;
                _model.wOnSiteRemark = MDContactNotesData.wOnSiteRemark ?? string.Empty;
                _model.wTranNo = ParamIn.bType == "POKER" ? "" : curGetRollTranInForPlaceByCageV2.wTranNo;
                _model.wIsValid = pIsValid;
                _model.wMDAgentType = MeetUpAgentTypeKey;
                _model.wRefRID = ParamIn.bType == "POKER" ? ParamIn.bRowID : 0;
                _model.wRefTable = ParamIn.bType == "POKER" ? ParamIn.bRefTable : "";


                //改為現在SELECT 了 MD 駐場接觸, 就用SAVE 的經手人 放進去,
                // MD 原跟進接觸 同一樣
                // 用SAVE 資料的經手人 密碼 去UPDATE
                if (SelectedMDType == "A") {
                    _model.wOnSiteContactBy = _model.wMDUpdBy;
                    _model.wMDFollowBy = MDContactNotesData.wFollowBy;
                } else {
                    _model.wOnSiteContactBy = MDContactNotesData.wOnSiteContactBy;
                    _model.wMDFollowBy = _model.wMDUpdBy;
                    _IsEditByMDFollow = 'Y';
                }
                //_model.wOnSiteContactBy = _model.wMDUpdBy ?? 0;
                //_model.wMDFollowBy = _model.wMDFollowBy ?? 0;
                _model.wMDUpdDt = DateTime.UtcNow.AddHours(8);
            }


            List<GetMDContactNotesLstResult> pLst = new List<GetMDContactNotesLstResult>();
            pLst.Add(_model);

            List<GetMDContactNotesDtlLstResult> pDtlLst = new List<GetMDContactNotesDtlLstResult>();

            if (MDContactNotesDtlLst != null && MDContactNotesDtlLst.Count > 0) {
                //到訪因素
                foreach (var item in MeetUpReasonCB.ItemList) {
                    if (item.IsSelected) {
                        MDContactNotesDtlLst.Where(r => r.wOption == item.Key).ToList().ForEach(r => r.wValue = "Y");
                    } else
                        MDContactNotesDtlLst.Where(r => r.wOption == item.Key).ToList().ForEach(r => r.wValue = "N");
                }

                // 轉介原跟進
                MDContactNotesDtlLst.Where(r => r.wCategory == "MD_TRANFOLLOW").ToList().ForEach(r => r.wValue = "N"); //reset 
                MDContactNotesDtlLst.Where(r => r.wOption == ReferralFollowKey).ToList().ForEach(r => r.wValue = "Y");
                //服務接觸
                foreach (var item in ServiceChoiceCB.ItemList) {
                    if (item.IsSelected) {
                        MDContactNotesDtlLst.Where(r => r.wOption == item.Key).ToList().ForEach(r => r.wValue = "Y");
                    } else
                        MDContactNotesDtlLst.Where(r => r.wOption == item.Key).ToList().ForEach(r => r.wValue = "N");
                }
                //本場接觸身份
                MDContactNotesDtlLst.Where(r => r.wOption == MeetUpAgentTypeKey).ToList().ForEach(r => r.wValue = "Y");

                //已交換通訊
                foreach (var item in SwitchedCommCB.ItemList) {
                    if (item.IsSelected) {
                        MDContactNotesDtlLst.Where(r => r.wOption == item.Key).ToList().ForEach(r => r.wValue = "Y");
                    } else
                        MDContactNotesDtlLst.Where(r => r.wOption == item.Key).ToList().ForEach(r => r.wValue = "N");
                }
                pDtlLst.AddRange(MDContactNotesDtlLst);
            }



            SetProcessMDContactNotesRt _rt = new SetProcessMDContactNotesRt();
            _rt.pLst = pLst.ToArray();
            _rt.pDltLst = pDtlLst.ToArray();
            _rt.bActionType = _model.wMDContactRID == 0 ? 'I' : 'U';
            _rt.pIsEditbyMDFollow = _IsEditByMDFollow;
            _rt.bMainCompNo = LoginInfo.wCompMainNo;

            try {
                IsBusy = true;
                SetBaseRp _rtn = await __repository.SetProcessMDContactNotes(_rt);
                if (_rtn.msg == "OK") {

                    //SendSMS(_rtn.ReturnRowID == 0 ? (_model.wMDContactRID ?? 0) : _rtn.ReturnRowID, _model); //OP#19397不Trigger SMS

                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    //PopupClose(true);
                    Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }


            } finally {
                IsBusy = false;
            }


        }

        private async void SendSMS(long pMDContactNotesRid, GetMDContactNotesLstResult _model) {
            GetSMSCustWinLossTripRp _rp = await __repository.GetSMSCustWinLossTripAsync(new GetSMSCustWinLossTripRt {
                pTableName = "eMDContactNotes",
                pTableRid = pMDContactNotesRid
            });
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            if ((_rp.msg == "" || _rp.msg == "OK") && _rp.wLst.Count() > 0) {

                Share.Models.SMS.SetSMSModel _sms_GamblersV2Model = new Share.Models.SMS.SetSMSModel();
                _sms_GamblersV2Model.wAgentCodeIn = _model.wAgentCodeIn;
                _sms_GamblersV2Model.SMSType = SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2;
                _sms_GamblersV2Model.MainCompNo = LoginInfo.wCompMainNo;
                _sms_GamblersV2Model.ActionType = _model.wMDContactRID == 0 ? 'I' : 'U';
                _sms_GamblersV2Model.RowID = pMDContactNotesRid;
                _sms_GamblersV2Model.pUpdBy = base.UpdateUserRid ?? 0;
                _sms_GamblersV2Model.pTripTableName = "eMDContactNotes";

                smsModelList.Add(_sms_GamblersV2Model);

                BaseSetSMS(smsModelList);
            }

        }

        private async void SaveAgentData() {
            AgentDtlResult.wUpdDt = DateTime.UtcNow.AddHours(8);

            var _rtn = await __repository.SetAgent(
                    new List<GetAgent_ByKeyResult>() { AgentDtlResult },
                    new List<GetUsrSMSTel_ByUserResult>(),
                    new List<GetUsrSMSGroupSetResult>(),
                    'U');

            if (_rtn.msg != "OK") {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            } else {
                string _contentChangeStr = Environment.NewLine;
                bool isSendSMS = false;

                Share.Models.SMS.SMSAgentUpdateChangeModel _org = new Share.Models.SMS.SMSAgentUpdateChangeModel {
                    wNickName = _OrgNickName ?? ""
                };

                Share.Models.SMS.SMSAgentUpdateChangeModel _new = new Share.Models.SMS.SMSAgentUpdateChangeModel {
                    wNickName = AgentDtlResult.wNickName ?? ""
                };

                _contentChangeStr += GetSMSAgentUpdateContentStr(_org, _new, ref isSendSMS);

                if (isSendSMS) {
                    List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    _smsModel.wAgentCodeIn = AgentDtlResult.wAgentCodeIn;
                    _smsModel.SMSType = SMSTemplateType.SMS_AGENTTYPE;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.RowID = AgentDtlResult.RowID;

                    Share.Models.SMS.SMSAgentUpdateModel _smsTmp = new Share.Models.SMS.SMSAgentUpdateModel();
                    _smsTmp.wAgentCode = AgentDtlResult.wAgentCode;
                    _smsTmp.wAgentCName = AgentDtlResult.wCName;
                    _smsTmp.wAgentEName = AgentDtlResult.wEName;
                    _smsTmp.wChangedContent = _contentChangeStr;
                    _smsTmp.wCageCName = LoginInfo.wCageCName;
                    _smsTmp.wCageEName = LoginInfo.wCageEName;
                    _smsTmp.wCurDateTime = AgentDtlResult.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                    _smsModel.pAgnetUpdateModel = _smsTmp;
                    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                    smsModelList.Add(_smsModel);
                    BaseSetSMS(smsModelList);
                }
            }
        }

        private string SetMeetUpReasonCBStr() {
            string str = string.Empty;
            foreach (var item in MeetUpReasonCB.ItemList.OrderBy(o => o.Key)) {
                if (item.IsSelected) {
                    str = string.IsNullOrEmpty(str) ? ("" + item.Title) : ((str + "\n") + item.Title);
                }

            }
            //MeetUpReasonCBStr = str;
            return str;
        }

        private string SetSwitchedCommStr() {
            string str = string.Empty;
            foreach (var item in SwitchedCommCB.ItemList.OrderBy(o => o.Key)) {
                if (item.IsSelected) {
                    str = string.IsNullOrEmpty(str) ? ("" + item.Title) : ((str + "\n") + item.Title);
                }
            }
            //SwitchedCommStr = str;
            return str;
        }
        private string SetServiceChoiceStr() {
            string str = string.Empty;
            foreach (var item in ServiceChoiceCB.ItemList.OrderBy(o => o.Key)) {
                if (item.IsSelected) {
                    str = string.IsNullOrEmpty(str) ? ("" + item.Title) : ((str + "\n") + item.Title);
                }
            }
            //ServiceChoiceStr = str;
            return str;
        }

        private void OnAgentTripDtlChangedCommand(object param) {
            if (param is GetAgentTripListByRollInTimeResult && param != null) {
                GetAgentTripListByRollInTimeResult _result = (GetAgentTripListByRollInTimeResult)param;
                //AgentTripDtlSelectedData = new GetAgentTripListByRollInTimeResult() {
                //    RowID = _result.RowID,
                //    wTripTitle = _result.wTripTitle,
                //    wDay = _result.wDay,
                //    wStartDateTime = _result.wStartDateTime,
                //    wEndDateTime = _result.wEndDateTime,
                //    wTripType = _result.wTripType

                //};

                CurAgentTripDtlByTranData = new GetAgentTripDtlByTranResult {
                    wTripRid = _result.RowID,
                    wTripTitle = _result.wTripTitle,
                    wTripDay = _result.wDay,
                    wStartDateTime = _result.wStartDateTime,
                    wEndDateTime = _result.wEndDateTime,
                    wTripType = _result.wTripType
                };
            }

        }

        private void OnSaveMDContactCommand() {
            if (!SaveMDContactValidation()) {
                ShowMessage(DialogType.Error, Lang.global_msgMissData);
                return;
            }


            Check_ActionCodeProcess("EDIT", new ModelBase() {
                bActionType = ActionType.EDIT
            }, ViewModelCode.PLACEV2MEETUP);
        }

        private void OnAddTravelCommand() {
            Check_ActionCodeProcess("INSERT", new ModelBase() {
                bActionType = ActionType.INSERT
            }, ViewModelCode.PLACEV2TRAVEL);

        }


        private void OnSaveTravelCommand() {

            //原跟進編輯權限
            //if (MeetUpAgentTypeKey != OrgMeetUpAgentTypeKey)
            //    Check_ActionCodeProcess("SAVETRAVEL", new ModelBase() {
            //        //bActionType = ActionType.SAVE
            //    }, ViewModelCode.PLACEV2TRAVEL);
            //else

            Check_ActionCodeProcess("EDIT", new ModelBase() {
                bActionType = ActionType.EDIT
            }, ViewModelCode.PLACEV2TRAVEL);

            //if (string.IsNullOrEmpty(MeetUpAgentTypeKey)) {
            //    ShowMessage(DialogType.Warning, Lang.statusPlsSelect + Lang.txtMeetUpAgentType);
            //    return;
            //}
            //Check_ActionCodeProcess("EDIT", new ModelBase() {

            //    bActionType = ActionType.EDIT
            //}, ViewModelCode.PLACEV2TRAVEL);


        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            int _ValidMTime = 60;
            string _ValidMTimeStr = SysInfo.GetLoginInfoSysParam("VALID_MDCONTACT_TIME", "");
            if (!string.IsNullOrEmpty(_ValidMTimeStr)) {
                Int32.TryParse(_ValidMTimeStr, out _ValidMTime);
            }

            if (pFunctionCd == "PLACEV2MEETUP" && pActionType == "EDIT") {
                if ((SysInfo.mSysTable.Where(x => x.wItemCode == "PlaceV2_NickName_Check_Switch" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "") == "Y"
                   && (string.IsNullOrEmpty(AgentDtlResult.wNickName) && IsNickNameEnabled == true)) {
                    ShowMessage(DialogType.Caution, Lang.txtMustFillNickName);
                } else if (IsNickNameEnabled == true && !Check_AgentNickname(AgentDtlResult.wNickName)) {
                    ShowMessage(DialogType.Error, Lang.msgAgent_Nickname_Error);
                } else {
                    if (string.IsNullOrEmpty(MeetUpAgentTypeKey) && _AuthIdentityKey != "CLIENT") {
                        ShowMessage(DialogType.Warning, Lang.statusPlsSelect + Lang.txtMeetUpAgentType);
                    } else if (SaveMDContactValidation()) {
                        SaveMDContact(
                            (
                              (ParamIn.bType == "POKER" ? true : (DateTime.Now >= curGetRollTranInForPlaceByCageV2.wInDateTime.Value && (DateTime.Now.Subtract(curGetRollTranInForPlaceByCageV2.wInDateTime.Value).TotalMinutes > _ValidMTime))
                               && (!string.IsNullOrEmpty(ServiceChoiceCB.SelectItemStr) || !string.IsNullOrEmpty(SwitchedCommCB.SelectItemStr))

                            )
                            || SelectedMDType == "A") ? 'N' : 'Y');


                        if (IsNickNameEnabled == true && AgentDtlResult.wNickName != _OrgNickName)
                            SaveAgentData();
                        //  } else {
                        //      ShowMessage(DialogType.Error, Lang.txtMsgUpdateUsrInMDUsrLst);
                        // }
                    } else {
                        //ShowMessage(DialogType.Error, Lang.global_msgFail);
                        ShowMessage(DialogType.Error, Lang.global_msgMissData);
                    }
                }

            } else if (pFunctionCd == "PLACEV2TRAVEL" && pActionType == "INSERT") {
                AddTravel();
            } else if (pFunctionCd == "PLACEV2TRAVEL" && (pActionType == "EDIT" || pActionType == "SAVETRAVEL")) {
                SaveTravel(pActionType);
            }

        }

        private bool IsVaildSaveContact() {
            bool _rtn = false;
            //base.UpdateUserRid
            if (SelectedMDType == "A")
                _rtn = true;
            else if (this.GetAgentFollowMD_ByAgentCodeInLst.Where(x => x.wUsrRid == base.UpdateUserRid).Any())
                _rtn = true;

            return _rtn;

        }

        private async Task LoadMDFollowList(string pAgentCodeIn) {
            try {
                GetAgentFollowMD_ByAgentCodeInRp _u = await __repository.GetAgentFollowMD_ByAgentCodeInAsync(new GetAgentFollowMD_ByAgentCodeInRt { pAgentCodeIn = pAgentCodeIn });

                if (_u.msg == "OK" && _u.wLst != null) {
                    GetAgentFollowMD_ByAgentCodeInLst = _u.wLst.ToList();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }


        }


        //private async void Load_AgentTypeRatio(string wAgentCodeIn) {
        //    GetAgentTypeRatioRp __agentTypeRatioRp = new GetAgentTypeRatioRp();


        //    __agentTypeRatioRp = await __repository.GetAgentTypeRatio(new GetAgentTypeRatioRt() {
        //        pAgentCodeIn = wAgentCodeIn
        //    });
        //    if (__agentTypeRatioRp.wLst != null) {
        //        AgentTypeRatioList = new ObservableCollection<GetAgentTypeRatioResult>(__agentTypeRatioRp.wLst);
        //        int wAgentCount, wGamblersCount;
        //        wAgentCount = wGamblersCount = 0;
        //        decimal wAgentCapital, wGamblersCapital;
        //        wAgentCapital = wGamblersCapital = decimal.Zero;
        //        if (AgentTypeRatioList.Any()) {
        //            wAgentCount = AgentTypeRatioList.Sum(s => s.wAgentCount) ?? 0;
        //            // wAgentCapital = AgentTypeRatioList.Sum(s => s.wAgentCapital) ?? 0;
        //            wGamblersCount = AgentTypeRatioList.Sum(s => s.wGamblersCount) ?? 0;
        //            //wGamblersCapital = AgentTypeRatioList.Sum(s => s.wGamblersCapital) ?? 0;
        //        }

        //        if (wAgentCount + wGamblersCount > 0) {
        //            wAgentCountRatio = (int)(((decimal)wAgentCount / (decimal)(wAgentCount + wGamblersCount)) * 100);
        //            wGamblersCountRatio = (100 - wAgentCountRatio);
        //        }
        //        //if (wAgentCapital + wGamblersCapital > 0) {
        //        //    wAgentCapitalRatio = (int)((wAgentCapital / (wAgentCapital + wGamblersCapital)) * 100);
        //        //    wGamblersCapitalRatio = (100 - wAgentCapitalRatio);
        //        //}
        //    }

        //    wRatioStr = "[" + Lang.txtMDDetermine + "] " + Lang.wGamblersRatio + wGamblersCountRatio + "% | " + wAgentCountRatio + "%" + Lang.wAgentRatio;
        //}

        private async void Load_AgentTypeRatio(string wAgentCodeIn) {
            GetMDContactNotesAgentTypeRatioRp __agentTypeRatioRp = new GetMDContactNotesAgentTypeRatioRp();


            __agentTypeRatioRp = await __repository.GetMDContactNotesAgentTypeRatioAsync(new GetMDContactNotesAgentTypeRatioRt() {
                pAgentCodeIn = wAgentCodeIn
            });


            if (__agentTypeRatioRp.wLst != null) {
                AgentTypeRatioList = new ObservableCollection<GetMDContactNotesAgentTypeRatioResult>(__agentTypeRatioRp.wLst);

                int wAgentCount, wGamblersCount;
                wAgentCount = wGamblersCount = 0;
                decimal wAgentCapital, wGamblersCapital;
                wAgentCapital = wGamblersCapital = decimal.Zero;
                if (AgentTypeRatioList.Any()) {
                    wAgentCount = AgentTypeRatioList.Sum(s => s.wAgentCount) ?? 0;
                    // wAgentCapital = AgentTypeRatioList.Sum(s => s.wAgentCapital) ?? 0;
                    wGamblersCount = AgentTypeRatioList.Sum(s => s.wGamblersCount) ?? 0;
                    //wGamblersCapital = AgentTypeRatioList.Sum(s => s.wGamblersCapital) ?? 0;
                }

                if (wAgentCount + wGamblersCount > 0) {
                    wAgentCountRatio = (int)(((decimal)wAgentCount / (decimal)(wAgentCount + wGamblersCount)) * 100);
                    wGamblersCountRatio = (100 - wAgentCountRatio);
                }
                //if (wAgentCapital + wGamblersCapital > 0) {
                //    wAgentCapitalRatio = (int)((wAgentCapital / (wAgentCapital + wGamblersCapital)) * 100);
                //    wGamblersCapitalRatio = (100 - wAgentCapitalRatio);
                //}
            }

            wRatioStr = "[" + Lang.txtMDDetermine + "] " + Lang.wGamblersRatio + wGamblersCountRatio + "% | " + wAgentCountRatio + "%" + Lang.wAgentRatio;
        }

        private async void LoadAuth() {
            var _agendCodein = "";

            GetAgentAuthByCodeInRp _rp = await __repository.GetAgentAuthByCodeInAsync(new GetAgentAuthByCodeInRt {
                pAgentCodeIn = ParamIn.bType == "POKER" ? ParamIn.bAgentCodeIn : curGetRollTranInForPlaceByCageV2.wAgentCodeIn,
                pType = ""
            });

            if (_rp.msg == "OK") {
                if (_rp.wLst.Count() > 0) {
                    _agendCodein = _rp.wLst.Where(m => m.wAuthIdentity == AuthIdentityKey).Select(s => s.wAgentCodeIn).FirstOrDefault();

                    //if (!string.IsNullOrEmpty(_agendCodein))
                    LoadMAgent(_agendCodein);
                    //else {
                    //    ShowMessage(DialogType.Error, Lang.global_msgNoRecord);
                    //}
                }
            }
        }

        private bool SaveMDContactValidation() {
            if (_AuthIdentityKey == "CLIENT") {
                return true;
            }
            if (SelectedMDType == "A") {
                if (/*string.IsNullOrEmpty(AuthIdentityKey) ||*/
                    (string.IsNullOrEmpty(AgentDtlResult.wNickName) && (IsNickNameEnabled)) ||
                    //    string.IsNullOrEmpty(MeetUpReasonCBStr) ||
                    string.IsNullOrEmpty(MeetUpReasonCB.SelectItemStr) ||
                    string.IsNullOrEmpty(ReferralFollowKey) ||
                    string.IsNullOrEmpty(ServiceChoiceCB.SelectItemStr) ||
                    string.IsNullOrEmpty(SwitchedCommCB.SelectItemStr) ||
                    string.IsNullOrEmpty(MDContactNotesData.wOnSiteRemark)
                    )
                    return false;
            } else {
                if (/*string.IsNullOrEmpty(AuthIdentityKey) ||*/
                     (string.IsNullOrEmpty(AgentDtlResult.wNickName) && (IsNickNameEnabled)) ||
                     string.IsNullOrEmpty(ServiceChoiceCB.SelectItemStr) ||
                     string.IsNullOrEmpty(SwitchedCommCB.SelectItemStr) ||
                     string.IsNullOrEmpty(MDContactNotesData.wContactRemark)
                     )
                    return false;
            }

            if (!string.IsNullOrEmpty(AgentDtlResult.wAgentCodeIn) || IsNickNameEnabled == false)
                return true;
            else
                return false;
        }

    }

}
