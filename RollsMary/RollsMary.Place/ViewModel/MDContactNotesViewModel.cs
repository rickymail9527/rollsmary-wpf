using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Place.ViewModel {

    /// <summary>
    /// MD駐場接觸
    /// </summary>
    public class MDContactNotesViewModel : Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MDContactNotesViewModel>(TypeKey);
        }

        #region private properties

        private IPlaceRepository __repository;
        #endregion private properties

        #region Constructor
        public MDContactNotesViewModel(IPlaceRepository repository) {
            __repository = repository;
        }
        #endregion
        #region properties
        private ObservableCollection<GetMDContactNotesLstResult> __MDContactNotesLstResult;
        public ObservableCollection<GetMDContactNotesLstResult> MDContactNotesLstResult {
            get { return __MDContactNotesLstResult; }
            set {

                Set(() => MDContactNotesLstResult, ref __MDContactNotesLstResult, value);
            }
        }

        private DataList<GetMDContactNotesLstResult> __MDContactNotesLst;
        public DataList<GetMDContactNotesLstResult> MDContactNotesLst {
            get { return __MDContactNotesLst; }
            set {

                Set(() => MDContactNotesLst, ref __MDContactNotesLst, value);
                if (MDContactNotesLst != null) {
                    MDContactNotesLst.ItemPropertyChanged -= MDContactNotesLst_PropertyChanged;
                    MDContactNotesLst.ItemPropertyChanged += MDContactNotesLst_PropertyChanged;
                }
            }
        }

        private GetMDContactNotesLstResult __GetMDContactNote;
        public GetMDContactNotesLstResult GetMDContactNote {
            get { return __GetMDContactNote; }
            set {

                Set(() => GetMDContactNote, ref __GetMDContactNote, value);
            }
        }


        private ObservableCollection<GetMDContactNotesDtlLstResult> __MDContactNotesDtlLstResult;
        public ObservableCollection<GetMDContactNotesDtlLstResult> MDContactNotesDtlLstResult {
            get { return __MDContactNotesDtlLstResult; }
            set { Set(() => MDContactNotesDtlLstResult, ref __MDContactNotesDtlLstResult, value); }
        }


        #region Options
        private ObservableCollection<GetMDContactNotesDtlLstResult> __FatorLst;
        public ObservableCollection<GetMDContactNotesDtlLstResult> FatorLst {
            get { return __FatorLst; }
            set { Set(() => FatorLst, ref __FatorLst, value); }
        }

        private ObservableCollection<GetMDContactNotesDtlLstResult> __TranFollowLst;
        public ObservableCollection<GetMDContactNotesDtlLstResult> TranFollowLst {
            get { return __TranFollowLst; }
            set { Set(() => TranFollowLst, ref __TranFollowLst, value); }
        }
        private ObservableCollection<GetMDContactNotesDtlLstResult> __SerCounterLst;
        public ObservableCollection<GetMDContactNotesDtlLstResult> SerCounterLst {
            get { return __SerCounterLst; }
            set { Set(() => SerCounterLst, ref __SerCounterLst, value); }
        }

        private ObservableCollection<GetMDContactNotesDtlLstResult> __IdentityLst;
        public ObservableCollection<GetMDContactNotesDtlLstResult> IdentityLst {
            get { return __IdentityLst; }
            set { Set(() => IdentityLst, ref __IdentityLst, value); }
        }

        private ObservableCollection<GetMDContactNotesDtlLstResult> __SwitchedCommLst;
        public ObservableCollection<GetMDContactNotesDtlLstResult> SwitchedCommLst {
            get { return __SwitchedCommLst; }
            set { Set(() => SwitchedCommLst, ref __SwitchedCommLst, value); }
        }
        #endregion


        private Visibility _VisFatorLst;
        public Visibility VisFatorLst {
            get { return _VisFatorLst; }
            set { Set(() => VisFatorLst, ref _VisFatorLst, value); }

        }

        private Visibility _VisTranFollowLst;
        public Visibility VisTranFollowLst {
            get { return _VisTranFollowLst; }
            set { Set(() => VisTranFollowLst, ref _VisTranFollowLst, value); }

        }

        private Visibility _VisIdentityLst;
        public Visibility VisIdentityLst {
            get { return _VisIdentityLst; }
            set { Set(() => VisIdentityLst, ref _VisIdentityLst, value); }

        }

        private Visibility _VisSwitchedCommLst;
        public Visibility VisSwitchedCommLst {
            get { return _VisSwitchedCommLst; }
            set { Set(() => VisSwitchedCommLst, ref _VisSwitchedCommLst, value); }

        }

        private Visibility _VisMDContactRate;
        public Visibility VisMDContactRate {
            get { return _VisMDContactRate; }
            set { Set(() => VisMDContactRate, ref _VisMDContactRate, value); }

        }

        private Visibility _VisMDFollowRate;
        public Visibility VisMDFollowRate {
            get { return _VisMDFollowRate; }
            set { Set(() => VisMDFollowRate, ref _VisMDFollowRate, value); }

        }

        private bool _IsTravelPeriodEnabled = true;
        public bool IsTravelPeriodEnabled {
            get { return _IsTravelPeriodEnabled; }
            set { Set(() => IsTravelPeriodEnabled, ref _IsTravelPeriodEnabled, value); }

        }

        private string _MDContactCountTitle;
        public string MDContactCountTitle {
            get { return _MDContactCountTitle; }
            set { Set(() => MDContactCountTitle, ref _MDContactCountTitle, value); }

        }

        private int _TravelPeriod;
        public int TravelPeriod {
            get { return _TravelPeriod; }
            set { Set(() => TravelPeriod, ref _TravelPeriod, value); }

        }

        private long __rowId;
        private long? __refRowId;
        #endregion

        #region Command    
        private ICommand _EditTripCommand;
        public ICommand EditTripCommand {
            get {
                if (_EditTripCommand == null) {
                    _EditTripCommand = new RelayCommand(OnEditTripCommand);
                }
                return _EditTripCommand;
            }
        }

        private ICommand _ResetTripCommand;
        public ICommand ResetTripCommand {
            get {
                if (_ResetTripCommand == null) {
                    _ResetTripCommand = new RelayCommand(OnResetTripCommand);
                }
                return _ResetTripCommand;
            }
        }

        #endregion

        #region public functions
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PLACE_MDCONTACTNOTES;
            //ModuleTitle = Lang.typePLACE_MDFLOOR_Core;
            //TitleName = Lang.typePLACE_MDFLOOR_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                __rowId = (long)ParamIn.bRowID;
                if (ParamIn.bFunctionCd == "ONSITECONTACT") {
                    ModuleTitle = Lang.typePLACE_MDCONTACTNOTES_Core;
                    TitleName = Lang.typePLACE_MDCONTACTNOTES_Core;
                    MDContactCountTitle = Lang.txtMDContactCount;
                } else {
                    ModuleTitle = Lang.action_FOLLOWCONTACT_type;
                    TitleName = Lang.action_FOLLOWCONTACT_type;
                    MDContactCountTitle = Lang.txtMDFollowCount;
                }
            }
            LoadData();
            SetControlVisibility();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //DateTime? _travelPeriodFromDt = MDContactNotesLst.Select(s => s.wTravelPeriodFromDt).FirstOrDefault();
            //DateTime? _travelPeriodToDt = MDContactNotesLst.Select(s => s.wTravelPeriodToDt).FirstOrDefault();
            //if (_travelPeriodFromDt == null || _travelPeriodToDt == null) {
            //    ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing + ": " + Lang.global_txtStartDate + "," + Lang.global_txtEndDate);
            //    return false;
            //}

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pActionType == "EDITTRIP") {
                Messenger.Default.Register<PopupReturnMessage>(this, "PLACE_TRIPLST", m => {
                    Messenger.Default.Unregister<PopupReturnMessage>(this, "PLACE_TRIPLST");
                    if (m.pResult == PopupResultType.Success) {
                        if (m.pResultModel != null) {
                            if (m.pResultModel is MDContactNotesModel && m.pResultModel != null) {
                                MDContactNotesModel _rtnModel = (MDContactNotesModel)m.pResultModel;
                                //MDContactNotesLst.ToList().ForEach(r => r.wTravelPeriodFromDt = null);
                                //MDContactNotesLst.ToList().ForEach(r => r.wTravelPeriodToDt = null);
                                //MDContactNotesLst.ToList().ForEach(r => r.wTravelPeriodFromDt = _rtnModel.wStartDateTime);
                                //MDContactNotesLst.ToList().ForEach(r => r.wTravelPeriodToDt = _rtnModel.wEndDateTime);

                                GetMDContactNote.wTripTitle = _rtnModel.wTripTitle;
                                GetMDContactNote.wTripRemark = _rtnModel.wRemark;
                                IsTravelPeriodEnabled = false;
                            }
                        }
                    }
                });

                MDContactNotesModel _model = new MDContactNotesModel();
                if (ParamIn.bData is MDContactNotesModel) {
                    _model = (MDContactNotesModel)ParamIn.bData;
                }
                CreatePopup("RollsMary.Marketing.dll", "RollsMary.Marketing.View.TripLstView", "PLACE_TRIPLST",
                        new ModelBase() { bData = _model, bFunctionCd = "PLACE_TRIPLST" }, true, ActionType.NONE, false);
            }
        }

        #endregion

        #region private functions
        private async void LoadData() {
            try {
                IsBusy = true;
                GetMDContactNotesLstRt _rt = new GetMDContactNotesLstRt() { pRowID = __rowId, bMainCompNo = LoginInfo.wCompNo, bCageCodeIn = LoginInfo.wCageCodeIn, pYearMth = LoginInfo.wYearMth };
                GetMDContactNotesLstRp _a = await __repository.GetMDContactNotesLstAsync(_rt);

                if (_a.msg == "OK") {
                    if (_a.wRecordCount > 0) {
                        //_a.wLst.ToList().ForEach(r => r.wTravelPeriodFromDt = r.wTravelPeriodFromDt == null ? r.wTripStartDateTime : r.wTravelPeriodFromDt);
                        //_a.wLst.ToList().ForEach(r => r.wTravelPeriodToDt = r.wTravelPeriodToDt == null ? r.wTripEndDateTime : r.wTravelPeriodToDt);

                        MDContactNotesLstResult = new ObservableCollection<GetMDContactNotesLstResult>(_a.wLst);
                        MDContactNotesLstResult.ToList().ForEach(r => r.wMDContactCount = ParamIn.bFunctionCd == "ONSITECONTACT" ? r.wMDContactCount : r.wMDFollowCount);

                        MDContactNotesLst = new DataList<GetMDContactNotesLstResult>(_a.wLst);

                        GetMDContactNote = (from o in _a.wLst
                                            select new GetMDContactNotesLstResult() {
                                                RowID = o.RowID,
                                                //wTravelPeriodFromDt = o.wTravelPeriodFromDt,
                                                //wTravelPeriodToDt = o.wTravelPeriodToDt,
                                                wAgentType = o.wAgentType,
                                                wFieldIdentity = o.wFieldIdentity,
                                                wContactRemark = o.wContactRemark,
                                                wInDateTimeMonCount = o.wInDateTimeMonCount,
                                                wMDContactRate = o.wMDContactRate,
                                                wMDFollowRate = o.wMDFollowRate,
                                                wTripRid = o.wTripRid,
                                                wTripRemark = o.wTripRemark,
                                                wTripTitle = o.wTripTitle
                                            }).FirstOrDefault();

                        __refRowId = _a.wLst.ToList().Select(s => s.wMDContactRID).FirstOrDefault();

                        //DateTime? _travelPeriodFromDt = GetMDContactNote.wTravelPeriodFromDt;
                        //DateTime? _travelPeriodToDt = GetMDContactNote.wTravelPeriodToDt;
                        //if (_travelPeriodFromDt != null && _travelPeriodToDt != null) {
                        //    TravelPeriod = (_travelPeriodToDt - _travelPeriodFromDt).Value.Days + 1;
                        //    _IsTravelPeriodEnabled = false;
                        //}

                        LoadOptionData();
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadOptionData() {
            try {
                IsBusy = true;
                GetMDContactNotesDtlLstRt _rt = new GetMDContactNotesDtlLstRt() { pRefRowID = __refRowId ?? -1 };
                GetMDContactNotesDtlLstRp _a = await __repository.GetMDContactNotesDtlLstAsync(_rt);

                if (_a.msg == "OK") {
                    if (_a.wRecordCount > 0) {
                        List<GetMDContactNotesDtlLstResult> wLst = _a.wLst.ToList();
                        MDContactNotesDtlLstResult = new ObservableCollection<GetMDContactNotesDtlLstResult>(wLst);
                        FatorLst = new ObservableCollection<GetMDContactNotesDtlLstResult>(wLst.Where(r => r.wCategory == "MD_VISFATOR").ToList());//到訪因素
                        TranFollowLst = new ObservableCollection<GetMDContactNotesDtlLstResult>(wLst.Where(r => r.wCategory == "MD_TRANFOLLOW").ToList());//轉介原跟進
                        SerCounterLst = new ObservableCollection<GetMDContactNotesDtlLstResult>(wLst.Where(r => r.wCategory == "MD_SERCOUNTER").ToList());//服務接觸
                        IdentityLst = new ObservableCollection<GetMDContactNotesDtlLstResult>(wLst.Where(r => r.wCategory == "MD_IDENTITY").ToList());//本場接觸戶口身份
                        SwitchedCommLst = new ObservableCollection<GetMDContactNotesDtlLstResult>(wLst.Where(r => r.wCategory == "MD_SWITCHEDCOMM").ToList());//已交換通訊

                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                }
            } finally {
                IsBusy = false;
            }
        }


        private async void SaveData() {
            GetMDContactNotesLstResult _model = MDContactNotesLstResult.FirstOrDefault();
            var _IsEditByMDFollow = 'N';
            //_model.wTravelPeriodFromDt = MDContactNotesLst.Select(s => s.wTravelPeriodFromDt).FirstOrDefault();
            //_model.wTravelPeriodToDt = MDContactNotesLst.Select(s => s.wTravelPeriodToDt).FirstOrDefault();
            _model.wMDUpdBy = base.UpdateUserRid ?? 0;
            _model.wAgentType = string.IsNullOrEmpty(GetMDContactNote.wAgentType) ? "" : GetMDContactNote.wAgentType;
            _model.wFieldIdentity = string.IsNullOrEmpty(GetMDContactNote.wFieldIdentity) ? "" : GetMDContactNote.wFieldIdentity;
            _model.wContactRemark = GetMDContactNote.wContactRemark;
            if (ParamIn.bFunctionCd == "ONSITECONTACT") {
                _model.wOnSiteContactBy = _model.wMDUpdBy;
            } else {
                _model.wMDFollowBy = _model.wMDUpdBy;
                _IsEditByMDFollow = 'Y';
            }
            _model.wOnSiteContactBy = _model.wOnSiteContactBy ?? 0;
            _model.wMDFollowBy = _model.wMDFollowBy ?? 0;
            _model.wMDUpdDt = DateTime.UtcNow.AddHours(8);
            _model.wTripRid = GetMDContactNote.wTripRid;
            _model.wTripTitle = GetMDContactNote.wTripTitle;
            _model.wTripRemark = GetMDContactNote.wTripRemark;

            List<GetMDContactNotesLstResult> pLst = new List<GetMDContactNotesLstResult>();
            pLst.Add(_model);

            List<GetMDContactNotesDtlLstResult> pDtlLst = new List<GetMDContactNotesDtlLstResult>();
            pDtlLst.AddRange(FatorLst.ToList());
            pDtlLst.AddRange(TranFollowLst.ToList());
            pDtlLst.AddRange(SerCounterLst.ToList());
            pDtlLst.AddRange(SwitchedCommLst.ToList());

            pDtlLst.ForEach(r => r.wMDContactNotesRid = __refRowId);
            // pDtlLst.ForEach(r => r.wCategory = string.IsNullOrEmpty(r.wCategory) ? r.wType : r.wCategory);
            //  pDtlLst.ForEach(r => r.wOption = string.IsNullOrEmpty(r.wOption) ? r.wCode : r.wOption);


            SetProcessMDContactNotesRt _rt = new SetProcessMDContactNotesRt();
            _rt.pLst = pLst.ToArray();
            _rt.pDltLst = pDtlLst.ToArray();
            _rt.pIsEditbyMDFollow = _IsEditByMDFollow;
            _rt.bActionType = _model.wMDContactRID == null ? 'I' : 'U';
            _rt.bMainCompNo = LoginInfo.wCompMainNo;

            try {
                IsBusy = true;
                SetBaseRp _rtn = await __repository.SetProcessMDContactNotes(_rt);
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    PopupClose(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            } finally {
                IsBusy = false;
            }

        }

        private void SetControlVisibility() {
            if (ParamIn.bFunctionCd == "ONSITECONTACT") {
                VisTranFollowLst = Visibility.Visible;
                VisMDContactRate = Visibility.Visible;
                VisMDFollowRate = Visibility.Collapsed;
                VisIdentityLst = Visibility.Collapsed;
                VisSwitchedCommLst = Visibility.Collapsed;

            } else if (ParamIn.bFunctionCd == "FOLLOWCONTACT") {
                VisTranFollowLst = Visibility.Collapsed;
                VisMDContactRate = Visibility.Collapsed;
                VisMDFollowRate = Visibility.Visible;
                VisIdentityLst = Visibility.Visible;
                VisSwitchedCommLst = Visibility.Visible;
            }
        }

        private void MDContactNotesLst_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            //switch (e.PropertyName) {
            //    case "wTravelPeriodFromDt":
            //    case "wTravelPeriodToDt":
            //        TravelPeriod = 0;
            //        DateTime? _travelPeriodFromDt = MDContactNotesLst.Select(s => s.wTravelPeriodFromDt).FirstOrDefault();
            //        DateTime? _travelPeriodToDt = MDContactNotesLst.Select(s => s.wTravelPeriodToDt).FirstOrDefault();
            //        if (_travelPeriodFromDt > _travelPeriodToDt) {
            //            if (e.PropertyName == "wTravelPeriodFromDt") {
            //                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgCheckFmDate, ((DateTime)_travelPeriodToDt).ToString(ConstantString.STR_DATE)));
            //                MDContactNotesLst.ToList().ForEach(r => r.wTravelPeriodFromDt = null);

            //            } else {
            //                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgCheckToDate, ((DateTime)_travelPeriodFromDt).ToString(ConstantString.STR_DATE)));
            //                MDContactNotesLst.ToList().ForEach(r => r.wTravelPeriodToDt = null);

            //            }
            //        } else if (_travelPeriodFromDt != null && _travelPeriodToDt != null && _travelPeriodToDt >= _travelPeriodFromDt) {
            //            TravelPeriod = (_travelPeriodToDt - _travelPeriodFromDt).Value.Days + 1;
            //        }

            //        break;
            //}
        }

        private void OnEditTripCommand() {
            Check_ActionCodeProcess("EDITTRIP", new ModelBase() {
                bActionType = ActionType.EDIT
            });
        }

        private void OnResetTripCommand() {
            //MDContactNotesLst.ToList().ForEach(r => r.wTravelPeriodFromDt = null);
            //MDContactNotesLst.ToList().ForEach(r => r.wTravelPeriodToDt = null);
            IsTravelPeriodEnabled = true;
        }
        #endregion



    }
}
