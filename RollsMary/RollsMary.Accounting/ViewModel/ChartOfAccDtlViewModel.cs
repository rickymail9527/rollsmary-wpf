using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Service;
using RollsMary.Accounting.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Accounting.ViewModel {
    public class ChartOfAccDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ChartOfAccDtlViewModel>(TypeKey);
        }

        #region private properties
        private IAccountingRepository __repository;
        #endregion

        #region Constructor
        public ChartOfAccDtlViewModel(IAccountingRepository repository) {
            __repository = repository;
        }
        #endregion

        #region getters and setters
        //private GetGlCoaLstResult _GlCoaResult;
        //public GetGlCoaLstResult GlCoaResult {
        //    get { return _GlCoaResult; }
        //    set {
        //        Set(() => GlCoaResult, ref _GlCoaResult, value);
        //    }
        //}

        private UcChartOfAccViewModel _UcChartOfAccVM;
        public UcChartOfAccViewModel UcChartOfAccVM {
            get {
                if (_UcChartOfAccVM == null) {
                    _UcChartOfAccVM = new UcChartOfAccViewModel();
                }
                return _UcChartOfAccVM;
            }
            set {
                Set(() => UcChartOfAccVM, ref _UcChartOfAccVM, value);
            }
        }
        #endregion

        #region public Function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CHARTOFACCDTL;
            ModuleTitle = Lang.typeCHARTOFACC_Core;
            SetDtlTitleName(Lang.typeCHARTOFACCDTL_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcChartOfAccVM.GlCoaResult.wAcctCode) || string.IsNullOrEmpty(UcChartOfAccVM.GlCoaResult.wParentAcctCode) || !"12345678".Contains(UcChartOfAccVM.GlCoaResult.wAcctGrp)) {
                ShowMessage(DialogType.Caution, Lang.global_msgAccountingCodeInvalid);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            UcChartOfAccVM.GlCoaResult.wRecordState = 0;//這個popup只有新增的保存功能
            SaveData();
            base.Run_SaveCommand();
        }

        #endregion

        #region private function
        private void LoadData() {
            if (ParamIn != null && ParamIn.bData is GetGlCoaLstResult) {
                UcChartOfAccVM.GlCoaResult = ParamIn.bData as GetGlCoaLstResult;
                //UcChartOfAccVM.SetData();
                UcChartOfAccVM.AccCodeIsEnabled = true;
            }
        }

        private async void SaveData() {
            UcChartOfAccVM.SetAcctGrp();
            //UcChartOfAccVM.SetNormBal();
            UcChartOfAccVM.GlCoaResult.wUpdDt = Utils.Now;
            UcChartOfAccVM.GlCoaResult.wUpdBy = base.UpdateUserRid ?? 0;
            SetBaseRp _rtn = await __repository.SetGlCoa(new List<GetGlCoaLstResult>() { UcChartOfAccVM.GlCoaResult });
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }
        #endregion
    }
}
