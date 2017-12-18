using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Marketing.ViewModel {
    public class TripDtlRelateViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {

            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TripDtlRelateViewModel>(TypeKey);
        }

        private IMarketingRepository _repository;
        public TripDtlRelateViewModel(IMarketingRepository repository) {
            _repository = repository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TRIPDTLRELATE;
            SetDtlTitleName(Lang.txtTripRelate);
            ModuleTitle = Lang.txtTripRelate;
            base.Set_ViewModel();
        }

        private GetTripDtlResult _TripResult;
        public GetTripDtlResult TripResult {
            get { return _TripResult; }
            set { Set(() => TripResult, ref _TripResult, value); }
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }


        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        private async void SaveData() {
            try {
                IsBusy = true;
                TripResult.RecordState = "U";
                List<GetTripDtlResult> _list = new List<GetTripDtlResult>();
                _list.Add(TripResult);
                SetTripDtlRt _rt = new SetTripDtlRt() {
                    pTripDtlList = _list.ToArray()
                };
                SetBaseRp _rtn = await _repository.SetTripDtl(_rt);
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    PopupClose(true);
                } else {
                    string _msg = _rtn.msg;
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                //Dtl
                GetTripDtlRt _dtlRt = new GetTripDtlRt() { pRowID = ParamIn.bRowID };
                GetTripDtlRp _dtlRp = await _repository.GetTripDtl(_dtlRt);
                if (_dtlRp.msg == "OK") {
                    TripResult = _dtlRp.wLst.FirstOrDefault();

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _dtlRp.msg);
                }

            } finally {
                IsBusy = false;

            }
        }


    }
}
