using RollsMary.Rolling.Model.Messages;
using RollsMary.Rolling.RollingService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Rolling.ViewModel {
    /// <summary>
    /// 本更電投存卡數
    /// </summary>
    public class CustChipTranTBShiftViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CustChipTranTBShiftViewModel>(TypeKey);
        }

        public CustChipTranTBShiftViewModel() {
        }

        #region "getters and setters"
        private decimal _TotalAmount;

        public decimal TotalAmount {
            get { return _TotalAmount; }
            set { Set(() => TotalAmount, ref _TotalAmount, value); }
        }

        private ObservableCollection<GetCounterCustChipTranResult> _CustChipTranLstResult;

        public ObservableCollection<GetCounterCustChipTranResult> CustChipTranLstResult {
            get { return _CustChipTranLstResult; }
            set { Set(() => CustChipTranLstResult, ref _CustChipTranLstResult, value); }
        }
        #endregion  "getters and setters"


        //Comman


        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CUSTCHIPTRANTBSHIFT;
            //@@ModuleTitle = "CustChipTranTBShift";
            TitleName = Lang.txtCustChipTranTBShift;
            base.Set_ViewModel();
        }
        public override void Preload() {
            TotalAmount = 0;
            LoadData();
            base.Preload();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCounterCustChipTranResult>(pListView);
        //}

        #endregion public functions

        #region "private functions"
        private void LoadData() {
            IsBusy = true;
            try {
                ViewCustChipTranMessage param = (ParamIn is ViewCustChipTranMessage) ? (ViewCustChipTranMessage)ParamIn : (ViewCustChipTranMessage)ParamIn.bData;
                CustChipTranLstResult = new ObservableCollection<GetCounterCustChipTranResult>(param.pCounterCustChipTranData);

                if (CustChipTranLstResult != null && CustChipTranLstResult.Count() > 0) {
                    decimal _type_CS_Sum = CustChipTranLstResult.Where(w => w.wTranType == "CS").Sum(s => s.wCashChip ?? 0);
                    decimal _type_CR_Sum = CustChipTranLstResult.Where(w => w.wTranType == "CR").Sum(s => s.wCashChip ?? 0);
                    TotalAmount = _type_CS_Sum - _type_CR_Sum;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }

        }

        #endregion
    }
}
