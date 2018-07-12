using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Marker.ViewModel.UserControls {
    public class UcCfIOUBonusDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCfIOUBonusDtlViewModel>(TypeKey);
        }

        private MarkerRepository _repository = new MarkerRepository();

        public UcCfIOUBonusDtlViewModel() {
        }

        #region Set
        //外部調用的時候需要給Mode其賦值
        private string _TranNo;
        public string TranNo {
            get { return _TranNo; }
            set {
                Set(() => TranNo, ref _TranNo, value);
            }
        }
        #endregion

        #region getters and setters
        private ObservableCollection<GetIOUBonusWorkListDtlResult> _IOUBonusWorkListDtlResult;
        public ObservableCollection<GetIOUBonusWorkListDtlResult> IOUBonusWorkListDtlResult {
            get { return _IOUBonusWorkListDtlResult; }
            set { Set(() => IOUBonusWorkListDtlResult, ref _IOUBonusWorkListDtlResult, value); }
        }

        private ObservableCollection<GetIOUBonusWorkListDtlResult> _IOUR_IOUBonusWorkListDtlResult;
        public ObservableCollection<GetIOUBonusWorkListDtlResult> IOUR_IOUBonusWorkListDtlResult {
            get { return _IOUR_IOUBonusWorkListDtlResult; }
            set { Set(() => IOUR_IOUBonusWorkListDtlResult, ref _IOUR_IOUBonusWorkListDtlResult, value); }
        }

        private ObservableCollection<GetIOUBonusWorkListDtlResult> _CHIP_IOUBonusWorkListDtlResult;
        public ObservableCollection<GetIOUBonusWorkListDtlResult> CHIP_IOUBonusWorkListDtlResult {
            get { return _CHIP_IOUBonusWorkListDtlResult; }
            set { Set(() => CHIP_IOUBonusWorkListDtlResult, ref _CHIP_IOUBonusWorkListDtlResult, value); }
        }
        #endregion

        #region public function

        public override void Set_ViewModel() {
            base.Set_ViewModel();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetIOUBonusWorkListDtlResult>(pListView);
        //}


        #endregion public function

        #region function
        public async void LoadData() {
            GetIOUBonusWorkListDtlRt _rt = new GetIOUBonusWorkListDtlRt() { };
            _rt.pRollTranNo = TranNo;

            GetIOUBonusWorkListDtlRp _c = await _repository.GetIOUBonusWorkListDtl(_rt);
            if (_c.msg == "OK") {
                if (_c.wRecordCount > 0) {
                    IsBusy = true;
                    IOUBonusWorkListDtlResult = new ObservableCollection<GetIOUBonusWorkListDtlResult>(_c.wLst);
                    IOUR_IOUBonusWorkListDtlResult = new ObservableCollection<GetIOUBonusWorkListDtlResult>(IOUBonusWorkListDtlResult.Where(q => q.wDataType == "IOUR"));
                    CHIP_IOUBonusWorkListDtlResult = new ObservableCollection<GetIOUBonusWorkListDtlResult>(IOUBonusWorkListDtlResult.Where(q => q.wDataType == "CHIP"));
                    IsBusy = false;

                } else {
                    if (IOUBonusWorkListDtlResult != null) {
                        IOUBonusWorkListDtlResult.Clear();
                    }
                    if (IOUR_IOUBonusWorkListDtlResult != null) {
                        IOUR_IOUBonusWorkListDtlResult.Clear();
                    }
                    if (CHIP_IOUBonusWorkListDtlResult != null) {
                        CHIP_IOUBonusWorkListDtlResult.Clear();
                    }
                    // ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
            }
        }
        #endregion
    }
}
