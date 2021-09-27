using RollsMary.Master.MasterService;
using RollsMary.Master.Model;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Threading;


namespace RollsMary.Master.ViewModel {
    public class InterestRateDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<InterestRateDtlViewModel>(TypeKey);
        }

        private MasterRepository _repository = new MasterRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.INTERESTRATEDTL;
            SetDtlTitleName(Lang.txtInterestRateDtl);
            //@@ModuleTitle = this.TitleName;

            base.Set_ViewModel();
        }

        public override void Preload() {
            //LoadCurrency();
            LoadYearMth();

            var param = ((EditInterestRateMessage)ParamIn);

            if (param.RowId > 0 && param.pActionType == 'U') {
                LoadData();
            } else {
                InterestRateResult = new GetInterestRate_ByRowIDResult() {
                    RowId = -1,
                    wUserLineGrp = LoginInfo.wLineGrp,
                    wYear = DateTime.UtcNow.AddHours(8).Year.ToString(),
                    wMonth = DateTime.UtcNow.AddHours(8).Month / 10 == 0 ? "0" + DateTime.UtcNow.AddHours(8).Month.ToString() : DateTime.UtcNow.AddHours(8).Month.ToString(),
                    wCurrCode = LoginInfo.wCurrCode,
                    wCanModify = 'Y',
                    wLocationGrp = LoginInfo.wCompLocationGrp
                };
            }

            base.Preload();
        }

        private GetInterestRate_ByRowIDResult _InterestRateResult;
        public GetInterestRate_ByRowIDResult InterestRateResult { get { return _InterestRateResult; } set { Set(() => InterestRateResult, ref _InterestRateResult, value); } }

        //private ObservableCollection<GetCurrencyResult> _CurrencyResult;
        //public ObservableCollection<GetCurrencyResult> CurrencyResult { get { return _CurrencyResult; } set { Set(() => CurrencyResult, ref _CurrencyResult, value); } }

        private List<string> _Years;
        public List<string> Years { get { return _Years; } set { Set(() => Years, ref _Years, value); } }

        private List<string> _Months;
        public List<string> Months { get { return _Months; } set { Set(() => Months, ref _Months, value); } }

        //Command Function
        public override bool Before_SaveCommand() {
            //Do Checking in Before Command, it will run before all action code checking
            if (InterestRateResult.wYear == null || InterestRateResult.wMonth == null || InterestRateResult.wCurrCode == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            if (InterestRateResult.wInterestRate <= 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrCannotBeNegativeOrZero);
                return false;
            }

            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            InterestRateResult.wUpdDt = DateTime.Now;
            InterestRateResult.wUpdBy = base.UpdateUserRid ?? 0;
            SaveData();
            //base.Run_SaveCommand();
        }

        public override void Run_CloseCommand() {

            //CreatePage(typeof(InterestRateLstView).Module.Name, typeof(InterestRateLstView).FullName, "INTERESTRATELST", null);

            base.Run_CloseCommand();
        }

        #region Function
        private async void LoadData() {
            GetInterestRate_ByRowIDRp _u = await _repository.GetInterestRate_ByRowId((ParamIn == null) ? -1 : ((EditInterestRateMessage)ParamIn).RowId);
            if (_u.msg == "OK") {
                InterestRateResult = _u.wLst;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }
        private void LoadYearMth() {
            var lstYears = new List<string>();
            int thisYear = DateTime.UtcNow.AddHours(8).Year;
            for (int i = thisYear - 3; i <= thisYear + 3; i++) {
                lstYears.Add(i.ToString());
            }
            Years = lstYears;
            List<string> lstMonths = new List<string>();
            for (int i = 1; i <= 12; i++) {
                string paddingStr = "0";

                if (i / 10 == 0)
                    lstMonths.Add(paddingStr + i.ToString());
                else
                    lstMonths.Add(i.ToString());
            }
            Months = lstMonths;
        }
        //private async void LoadCurrency() {
        //    GetCurrencyRp _u = await _repository.GetCurrency(null);
        //    if (_u.msg == "OK") {
        //        if (_u.wRecordCount > 0) {
        //            CurrencyResult = new ObservableCollection<GetCurrencyResult>(_u.mLst);
        //        }
        //        else {
        //            if (CurrencyResult != null)
        //                CurrencyResult.Clear();

        //            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
        //        }
        //    }
        //    else {
        //        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
        //    }
        //}
        private async void SaveData() {
            InterestRateResult.wUpdBy = base.UpdateUserRid ?? 0;
            SetBaseRp _rtn = await _repository.SetInterestRate(new List<GetInterestRate_ByRowIDResult>() { InterestRateResult }, ((EditInterestRateMessage)ParamIn).pActionType);
            if (_rtn.msg == "OK") {
                InterestRateResult.RowId = _rtn.ReturnRowID;
                ((EditInterestRateMessage)ParamIn).pActionType = 'U';
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + Lang.ResourceManager.GetString(_rtn.msg, Thread.CurrentThread.CurrentUICulture));
            }
        }

        //public override void px_ProcessAction(string pFunctionCd, string pActionType, MessageBase pParam) {
        //    //base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        //}

        #endregion
    }
}
