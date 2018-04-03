using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.Model;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Windows.Input;

namespace RollsMary.Place.ViewModel.PopUp {
    public class PopUpCustomerAddTravelModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {

            base.Cleanup();

            /*****一定要加***********************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PlaceCustDtlViewModelV2>(TypeKey);
            /************************************************/
        }

        private IPlaceRepository __repository;

        public PopUpCustomerAddTravelModel(IPlaceRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PLACEV2TRIP;

            base.Set_ViewModel();
        }

        private string _wAgentDisplay;
        public string wAgentDisplay {
            get { return _wAgentDisplay; }
            set {
                Set(() => wAgentDisplay, ref _wAgentDisplay, value);
            }
        }

        private string _wAgentCodeIn;
        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
            }
        }

        private string _wTripTitle;
        public string wTripTitle {
            get { return _wTripTitle; }
            set {
                Set(() => wTripTitle, ref _wTripTitle, value);
            }
        }

        private int _wTtlDay;
        public int wTtlDay {
            get { return _wTtlDay; }
            set {
                Set(() => wTtlDay, ref _wTtlDay, value);
            }
        }

        private string _wTripType;
        public string wTripType {
            get { return _wTripType; }
            set {
                Set(() => wTripType, ref _wTripType, value);
            }
        }

        private DateTime? _wStartTime;
        public DateTime? wStartTime {
            get { return _wStartTime; }
            set {
                Set(() => wStartTime, ref _wStartTime, value);
            }
        }

        private DateTime? _wEndTime;
        public DateTime? wEndTime {
            get { return _wEndTime; }
            set {
                Set(() => wEndTime, ref _wEndTime, value);
            }
        }

        private string _wLocationGrp;
        public string wLocationGrp {
            get { return _wLocationGrp; }
            set {
                Set(() => wLocationGrp, ref _wLocationGrp, value);
            }
        }

        private UcDateViewModel __UcDateVM_Start = null;
        public UcDateViewModel UcDateVM_Start {
            get {
                if (__UcDateVM_Start == null) {
                    __UcDateVM_Start = new UcDateViewModel();
                    __UcDateVM_Start.IsShowDate = true;
                    __UcDateVM_Start.IsShowTime = true;
                    __UcDateVM_Start.IsShowYear = false;
                    __UcDateVM_Start.IsShowYearMth = false;
                    __UcDateVM_Start.IsShowDateText = false;
                    __UcDateVM_Start.wDate = LoginInfo.wPlaceDate;
                    __UcDateVM_Start.wTime = LoginInfo.wPlaceDate;
                }
                if (__UcDateVM_Start != null) {
                    __UcDateVM_Start.PropertyChanged -= __UcDateVM_Start_PropertyChanged;
                    __UcDateVM_Start.PropertyChanged += __UcDateVM_Start_PropertyChanged;
                }
                return __UcDateVM_Start;
            }
        }


        private UcDateViewModel __UcDateVM_End = null;
        public UcDateViewModel UcDateVM_End {
            get {
                if (__UcDateVM_End == null) {
                    __UcDateVM_End = new UcDateViewModel();
                    __UcDateVM_End.IsShowDate = true;
                    __UcDateVM_End.IsShowTime = true;
                    __UcDateVM_End.IsShowYear = false;
                    __UcDateVM_End.IsShowYearMth = false;
                    __UcDateVM_End.IsShowDateText = false;
                    __UcDateVM_End.wDate = LoginInfo.wPlaceDate;
                    __UcDateVM_End.wTime = LoginInfo.wPlaceDate;
                }

                if (__UcDateVM_End != null) {
                    __UcDateVM_End.PropertyChanged -= __UcDateVM_End_PropertyChanged;
                    __UcDateVM_End.PropertyChanged += __UcDateVM_End_PropertyChanged;


                }
                return __UcDateVM_End;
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

        public override void Preload() {
            if (ParamIn is NewCustomerTravelModel) {
                NewCustomerTravelModel _pr = new NewCustomerTravelModel();
                _pr = (NewCustomerTravelModel)ParamIn;
                wAgentDisplay = _pr.pAgentDisplay;
                wAgentCodeIn = _pr.pAgentCodeIn;
                wStartTime = _pr.pStartTime;
                wEndTime = _pr.pEndTime;
                wLocationGrp = _pr.pLocationGrp;

            }
            base.Preload();
        }

        public async void AddTravel() {
            try {
                IsBusy = true;
                if (!BeforeSave()) {
                    return;
                }

                List<GetTripListResult> _tripLst = new List<GetTripListResult>() {
                    new GetTripListResult (){
                    wAgentCodeIn = wAgentCodeIn,
                    wTripTitle = wTripTitle,
                    wStartDateTime = UcDateVM_Start.wDateTime.Value,
                    wEndDateTime = UcDateVM_End.wDateTime.Value,
                    wRemark = string.Empty,
                    wTripType = wTripType,
                    wCreateBy=LoginInfo.wUserRid??0,
                    wUpdBy=LoginInfo.wUserRid??0,
                    wLocationGrp=wLocationGrp,
                    wType = "WALKIN",//新增trip的時候都算預約，在接觸的時候沒有預約就算WALKIN 
                    wStatus='A',
                    RecordState="I"
                    }
                };


                SetProcessTripRt _rt = new SetProcessTripRt() { pLst = _tripLst.ToArray(), bMainCompNo = LoginInfo.wCompMainNo, pReturnResultSet = 'N' };
                SetBaseRp _a = await __repository.SetProcessTrip(_rt);

                if (_a.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess + "\n");
                    PopupClose(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                }
            } finally {
                IsBusy = false;
            }


        }


        private bool BeforeSave() {
            bool _b = true;
            DateTime? _start = UcDateVM_Start.wDateTime;
            DateTime? _end = __UcDateVM_End.wDateTime;
            if (_start == null || _end == null) {
                ShowMessage(DialogType.Caution, Lang.global_MsgInfoDateMissing);
                _b = false;
            } else if (_start > _end) {
                ShowMessage(DialogType.Caution, Lang.msgStartDateValidation);
                _b = false;
            } else if (string.IsNullOrEmpty(wTripTitle)) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing);
                _b = false;
            } else if ((wStartTime != null && wEndTime != null) && (_start < wStartTime || wEndTime < _start || wStartTime > _end)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.txtRollInTimeMustInTripDate, wStartTime, wEndTime));
                _b = false;
            } else if ((wEndTime != null || wStartTime == null) && (wEndTime < _start || wEndTime > _end)) {
                ShowMessage(DialogType.Caution, Lang.txEndTimeMustInTripDate);
                _b = false;
            } else if ((wStartTime != null || wEndTime == null) && (wStartTime < _start || wStartTime > _end)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.txtRollInTimeMustInTripDate, wStartTime, wEndTime));
                _b = false;
            }


            return _b;
        }

        private void OnAddTravelCommand() {
            Check_ActionCodeProcess("EDIT", new ModelBase() {
                bActionType = ActionType.EDIT
            }, ViewModelCode.PLACEV2TRIP);

        }

        private void __UcDateVM_Start_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            SetTtlDayValue();
        }
        private void __UcDateVM_End_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            SetTtlDayValue();
        }

        private void SetTtlDayValue() {

            DateTime? _start = UcDateVM_Start.wDateTime;
            DateTime? _end = __UcDateVM_End.wDateTime;
            if (_start != null && _end != null) {
                if (_start > _end) {
                    ShowMessage(DialogType.Caution, Lang.msgStartDateValidation);
                }
                if (_end >= _start) {
                    wTtlDay = (_end - _start).Value.Days + 1;
                }
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "EDIT") {
                AddTravel();
            }
        }



    }
}
