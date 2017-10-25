using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Marketing.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class TripDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (UcAgentCdVM != null) {
                UcAgentCdVM.Cleanup();
            }
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TripDtlViewModel>(TypeKey);
        }

        private IMarketingRepository _repository;
        public TripDtlViewModel(IMarketingRepository repository) {
            _repository = repository;
        }


        #region "getters and setters"
        private GetTrip_ByRowIDResult _TripResult;
        public GetTrip_ByRowIDResult TripResult {
            get { return _TripResult; }
            set {
                Set(() => TripResult, ref _TripResult, value);
                if (TripResult != null) {
                    TripResult.PropertyChanged -= TripResult_PropertyChanged;
                    TripResult.PropertyChanged += TripResult_PropertyChanged;
                }
            }
        }

        private void TripResult_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wStartDateTimeNull":
                case "wEndDateTimeNull":
                    DateTime? _fromDt = TripResult.wStartDateTimeNull;
                    DateTime? _toDt = TripResult.wEndDateTimeNull;
                    if (_fromDt > _toDt) {
                        if (e.PropertyName == "wStartDateTimeNull") {
                            ShowMessage(DialogType.Caution, string.Format(Lang.global_msgCheckFmDate, ((DateTime)_toDt).ToString(ConstantString.STR_DATE)));
                            TripResult.wStartDateTimeNull = null;
                        } else {
                            ShowMessage(DialogType.Caution, string.Format(Lang.global_msgCheckToDate, ((DateTime)_fromDt).ToString(ConstantString.STR_DATE)));
                            TripResult.wEndDateTimeNull = null;

                        }
                    }

                    break;
            }

        }

        private ObservableCollection<GetTripDtlLst_ByTripRidResult> _TripDtlLstResult;
        public ObservableCollection<GetTripDtlLst_ByTripRidResult> TripDtlLstResult {
            get { return _TripDtlLstResult; }
            set { Set(() => TripDtlLstResult, ref _TripDtlLstResult, value); }
        }



        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get { return __ucAgentCdVM; }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }


        public bool IsEnable {
            get {
                if ((ModelBase)ParamIn == null) {
                    return false;
                }
                return ((ModelBase)ParamIn).bActionType == ActionType.INSERT;
            }
        }

        public bool IsAddNew {
            get {
                if ((ModelBase)ParamIn == null) {
                    return true;
                }
                return ((ModelBase)ParamIn).bActionType == ActionType.INSERT;
            }
        }

        private bool _IsEditGridEnabled;
        public bool IsEditGridEnabled {
            get { return _IsEditGridEnabled; }
            set { Set(() => IsEditGridEnabled, ref _IsEditGridEnabled, value); }
        }


        #endregion "getters and setters"

        #region ICommand
        private ICommand _EditGrid;
        public ICommand EditGrid {
            get {
                if (_EditGrid == null) {
                    _EditGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _EditGrid;
            }
        }
        #endregion

        #region "public function"
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TRIPDTL;
            SetDtlTitleName(Lang.txtTripDtl);
            ModuleTitle = Lang.txtTripDtl;
            base.Set_ViewModel();
        }

        public override void Preload() {
            UcAgentCdVM = new UcAgentViewModel(this.FunctionCd);
            LoadData();
            RaisePropertyChanged("IsEnable");
            RaisePropertyChanged("IsAddNew");
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcAgentCdVM.wAgentCodeIn) || string.IsNullOrEmpty(TripResult.wTripType) ||TripResult.wStatus == '\0' || string.IsNullOrEmpty(TripResult.wTripTitle)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            DateTime? _fromDt = TripResult.wStartDateTimeNull;
            DateTime? _toDt = TripResult.wEndDateTimeNull;
            if (_fromDt == null || _toDt == null) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing + ": " + Lang.global_txtStartDate + "," + Lang.global_txtEndDate);
                return false;
            }

            TripResult.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #endregion "public function"

        #region "private function"
        private async void LoadData() {
            try {
                IsBusy = true;
                IsBusy2 = true;

                GetByRowIdRt _rt = new GetByRowIdRt() { RowID = (ParamIn == null) ? -1 : ((ModelBase)ParamIn).bRowID };
                GetTrip_ByRowIDRp _rp = await _repository.GetTrip_ByRowID(_rt);
                if (_rp.msg == "OK") {
                    TripResult = _rp.wLst.FirstOrDefault();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

                if (TripResult != null) {
                    UcAgentCdVM.wAgentCodeIn = TripResult.wAgentCodeIn;
                    UcAgentCdVM.wIsEnabled = false;
                    TripResult.RecordState = "U";
                    TripResult.wStartDateTimeNull = TripResult.wStartDateTime;
                    TripResult.wEndDateTimeNull = TripResult.wEndDateTime;
                } else {
                    TripResult = new GetTrip_ByRowIDResult() {
                        RowID = -1,
                        wTripTitle = "",
                        wRemark = "",
                        wType = "BOOKING", //2017-09-23 新增trip的時候都算預約，在接觸的時候沒有預約就算WALKIN 
                        wTripType = "ROLLING",
                        wStatus = 'O',
                        wCreateDateTime = DateTime.UtcNow.AddHours(8),
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wUpdBy = LoginInfo.wUserRid ?? 0,
                        RecordState = "I"
                    };
                }
                IsBusy = false;

                //Dtl
                GetTripDtlLst_ByTripRidRt _dtlRt = new GetTripDtlLst_ByTripRidRt() { pTripRid = TripResult.RowID };
                GetTripDtlLst_ByTripRidRp _dtlRp = await _repository.GetTripDtlLst_ByTripRid(_dtlRt);
                if (_dtlRp.msg == "OK") {
                    TripDtlLstResult = new ObservableCollection<GetTripDtlLst_ByTripRidResult>(_dtlRp.wLst);

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _dtlRp.msg);
                }

            } finally {
                IsBusy = false;
                IsBusy2 = false;
            }
        }

        private async void SaveData() {
            try {
                IsBusy = true;
                List<GetTrip_ByRowIDResult> _list = new List<GetTrip_ByRowIDResult>();
                _list.Add(TripResult);
                SetProcessTripRt _rt = new SetProcessTripRt() {
                    pTripData = _list.ToArray(),
                    pTripDtlListData = (new List<GetTripDtlLst_ByTripRidResult>()).ToArray()

                };
                SetBaseRp _rtn = await _repository.SetProcessTrip(_rt);
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    if (ParamIn != null && ParamIn.bFunctionCd == "PLACE_TRIPDTL") {
                        PopupClose(true);
                    } else {
                        Run_CloseCommand();
                    }
                } else {
                    string _msg = _rtn.msg;
                    if (_rtn.ErrCode == 100001) {
                        _msg = Lang.msgErrorTripConflict;
                    }
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            ModelBase _param = new ModelBase() { bRowID = ((GetTripDtlLst_ByTripRidResult)pRecord).RowID, bActionType = ActionType.UPDATE, bPageActionType = "U" };
            Check_ActionCodeProcess("UPDATE", _param, "TRIPDTLRELATE");
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            Messenger.Default.Register<PopupReturnMessage>(this, "TRIPDTLRELATE", m => {
                Messenger.Default.Unregister<PopupReturnMessage>(this, "TRIPDTLRELATE");
                if (m.pResult == PopupResultType.Success) {
                    LoadData();
                }
            });
            CreatePopup(typeof(TripDtlRelateView).Module.Name, typeof(TripDtlRelateView).FullName, "TRIPDTLRELATE", pParam, true, ActionType.UPDATE);


        }
        #endregion "private function"


    }
}
