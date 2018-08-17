using RollsMary.Rolling.Model;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;


namespace RollsMary.Rolling.ViewModel {
    public class CounterBalRollingAmtViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CounterBalRollingAmtViewModel>(TypeKey);
        }

        #region private properties
        private RollingRepository _repository = new RollingRepository();
        #endregion private properties

        public CounterBalRollingAmtViewModel() {

        }

        #region getters and setters
        private ObservableCollection<GetCounterBalV3_RollingAmtResult> _CounterBalV3_RollingAmtList;
        public ObservableCollection<GetCounterBalV3_RollingAmtResult> CounterBalV3_RollingAmtList {
            get { return _CounterBalV3_RollingAmtList; }
            set { Set(() => CounterBalV3_RollingAmtList, ref _CounterBalV3_RollingAmtList, value); }
        }

        #endregion getters and setters

        #region Commands

        #endregion Commands

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COUNTERBALROLLINGAMT;
            //TitleName = Lang.txtDetailInfo;
            base.Set_ViewModel();
        }
        public override void Preload() {
            if (ParamIn is CounterBalRollingAmtMessage) {
                CounterBalRollingAmtMessage _data = ParamIn as CounterBalRollingAmtMessage;
                if (_data != null) {
                    if (_data.pRangeType == "MONTH") {
                        this.TitleName = Lang.txtMthRollingTot;
                    } else if (_data.pRangeType == "DAY") {
                        this.TitleName = Lang.txtRollingDaily;
                    }
                    if (_data.pRangeType == "SHIFT") {
                        this.TitleName = Lang.txtRollingShift;
                    }
                }
            }
            LoadData();
            base.Preload();
        }

        #endregion public functions

        #region private functions
        private async void LoadData() {
            try {
                IsBusy = true;
                GetCounterBalV3_RollingAmtRt _rt = new GetCounterBalV3_RollingAmtRt();
                if (ParamIn is CounterBalRollingAmtMessage) {
                    CounterBalRollingAmtMessage _data = ParamIn as CounterBalRollingAmtMessage;
                    if (_data != null) {
                        _rt.pCompNo = _data.pCompNo;
                        _rt.pCageCodeIn = _data.pCageCodeIn;
                        _rt.pDate = _data.pDate;
                        _rt.pShift = _data.pShift;
                        _rt.pLineGrp = _data.pLineGrp;
                        _rt.pShowType = _data.pShowType;
                        _rt.pCounterChipCode = _data.pCounterChipCode;
                        _rt.pRangeType = _data.pRangeType;
                    }

                }
                GetCounterBalV3_RollingAmtRp _rp = await _repository.GetCounterBalV3_RollingAmt(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        CounterBalV3_RollingAmtList = new ObservableCollection<GetCounterBalV3_RollingAmtResult>(_rp.wLst);

                    } else {
                        if (CounterBalV3_RollingAmtList != null)
                            CounterBalV3_RollingAmtList.Clear();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);

                }
            } finally {
                IsBusy = false;
            }
        }

        #endregion private functions
    }
}
