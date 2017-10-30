using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.Model;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Place.View.PopUp;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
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
            FunctionCd = ViewModelCode.POP_CUSTOMERTRAVEL;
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

                return __MeetUpReasonCB;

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

        private GetAgentTripDtlByTranResult _curAgentTripDtlByTranData;
        public GetAgentTripDtlByTranResult curAgentTripDtlByTranData {
            get { return _curAgentTripDtlByTranData; }
            set {
                Set(() => curAgentTripDtlByTranData, ref _curAgentTripDtlByTranData, value);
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


        private string _SelectedMDType = "A";
        public string SelectedMDType {
            get { return _SelectedMDType; }
            set {
                Set(() => SelectedMDType, ref _SelectedMDType, value);
            }
        }


        private ICommand _AddTravelCommand;

        public ICommand AddTravelCommand {
            get {
                if (_AddTravelCommand == null) {
                    _AddTravelCommand = new RelayCommand(AddTravel);
                }
                return _AddTravelCommand;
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




        public override void Preload() {



            if (ParamIn.bData is GetRollTranInForPlaceByCageV2Result) {

                IsShowCheckInList = true;
                IsShowTravelEdit = true;

                GetRollTranInForPlaceByCageV2Data = new List<GetRollTranInForPlaceByCageV2Result>();

                curGetRollTranInForPlaceByCageV2 = (GetRollTranInForPlaceByCageV2Result)ParamIn.bData;

                wAgentDisplay = curGetRollTranInForPlaceByCageV2.wAgentCode_Display + " " + curGetRollTranInForPlaceByCageV2.wCName + " (" + curGetRollTranInForPlaceByCageV2.wNickName + ")";
                wMthRollCount = curGetRollTranInForPlaceByCageV2.wMthRollCount ?? 0;
                GetRollTranInForPlaceByCageV2Data.Add(curGetRollTranInForPlaceByCageV2);



                LoadMDContactNotes(new GetMDContactNotesDtlLstRt {

                    pRefRowID = curGetRollTranInForPlaceByCageV2.RowID
                });

                OnMDTypeChange();


            } else if (ParamIn.bData is GetCustWinLossTranByCompV2Result) {

                IsShowTravelList = true;
                curGetCustWinLossTranByCompV2 = (GetCustWinLossTranByCompV2Result)ParamIn.bData;


                LoadTravelList(new GetAgentTripListByRollInTimeRt {
                    pAgentCodeIn = curGetCustWinLossTranByCompV2.wAgentCodeIn,
                    pCompNo = curGetCustWinLossTranByCompV2.wCompNo,
                    pRollInTime = curGetCustWinLossTranByCompV2.wStartTime,
                    pRollTranRowID = curGetCustWinLossTranByCompV2.RowID


                });

                LoadTravel(new GetAgentTripDtlByTranRt {
                    pTranNo = curGetCustWinLossTranByCompV2.wRollTranNo,
                    pCustWinLossTranRowID = curGetCustWinLossTranByCompV2.RowID
                });


            }


            base.Preload();
        }

        private async void LoadTravelList(GetAgentTripListByRollInTimeRt _rt) {

            try {

                GetAgentTripListByRollInTimeRp _u = await __repository.GetAgentTripListByRollInTime(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        GetAgentTripListByRollInTimeData = _u.wLst.ToList();

                    }
                }


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }


        private async void LoadTravel(GetAgentTripDtlByTranRt _rt) {
            try {

                GetAgentTripDtlByTranRp _u = await __repository.GetAgentTripDtlByTranAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        curAgentTripDtlByTranData = _u.wLst.FirstOrDefault();

                    }
                }


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }


        private async void LoadMDContactNotes(GetMDContactNotesDtlLstRt _rt) {
            try {

                GetMDContactNotesDtlLstRp _u = await __repository.GetMDContactNotesDtlLstAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        foreach (var item in MeetUpReasonCB.ItemList) {
                            if (_u.wLst.Any(x => x.wOption == item.Key && x.wValue == "Y"))
                                item.IsSelected = true;
                        }

                        foreach (var item in ServiceChoiceCB.ItemList) {
                            if (_u.wLst.Any(x => x.wOption == item.Key && x.wValue == "Y"))
                                item.IsSelected = true;
                        }

                        if (_u.wLst.Any(x => x.wCategory == "MD_TRANFOLLOW" && x.wValue == "Y")) {
                            ReferralFollowKey = _u.wLst.Where(x => x.wCategory == "MD_TRANFOLLOW" && x.wValue == "Y").FirstOrDefault().wOption;
                        }


                    }
                }


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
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
                    pTranNo = curGetCustWinLossTranByCompV2.wRollTranNo
                },
                false, ActionType.NONE, true, true, false, ScrollBarVisibility.Auto, Lang.txtAddNewCustomerTravel);
            if (rtnResult)
                base.Run_CloseCommand(PopupResultType.Success);

        }

        private void OnMDTypeChange() {
            if (SelectedMDType == "A") {

                IsShowStay = true;
                IsShowFollow = false;
            } else {

                IsShowFollow = true;
                IsShowStay = false;
            }

        }

    }
}
