using RollsMary.Base.Model;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;

namespace RollsMary.Rolling.ViewModel.Popup {
    public class PopupRollingCenterICRViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRollingCenterICRViewModel>(TypeKey);
        }

        private RollingRepository _repository = new RollingRepository();
        private long? __UpdateAuthRid;


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPROLLINGICR;
            this.TitleName = Lang.type_ICR;

            //TitleName = Lang.txtContactRecord;
            base.Set_ViewModel();
        }

        public override void Preload() {

            //__PageAgentCodeIn = (((RollingTranModel)ParamIn).wAgentCodeIn);
            if (((RollingTranModel)ParamIn).wShowType == "ROLLING") {
                //  LoadIOUIHistory(((RollingTranModel)ParamIn).wBatchGuid, ((RollingTranModel)ParamIn).bRefNo);

                LoadICR(((RollingTranModel)ParamIn).wBatchGuid, ((RollingTranModel)ParamIn).bRefNo, "ROLLING");
            } else {
                //  LoadCardHistory(((RollingTranModel)ParamIn).wBatchGuid);
                LoadICR(((RollingTranModel)ParamIn).wBatchGuid, ((RollingTranModel)ParamIn).bRefNo, "ICR");
            }

            base.Preload();
        }

        public override bool Before_SaveCommand() {




            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {

            SaveData();
            base.Run_SaveCommand();

        }

        #region Data Binding



        private string _wAgentCName = "";
        public string wAgentCName {
            get {
                return _wAgentCName;
            }
            set {
                Set(() => wAgentCName, ref _wAgentCName, value);
            }

        }

        private string _wRefNo = "";
        public string wRefNo {
            get {
                return _wRefNo;
            }
            set {
                Set(() => wRefNo, ref _wRefNo, value);
            }

        }

        private decimal _wAmount = 0;
        public decimal wAmount {
            get {
                return _wAmount;
            }
            set {
                Set(() => wAmount, ref _wAmount, value);

            }

        }

        private decimal _wBalance = 0;
        public decimal wBalance {
            get {
                return _wBalance;
            }
            set {
                Set(() => wBalance, ref _wBalance, value);
            }

        }

        private decimal _wRolling = 0;
        public decimal wRolling {
            get {
                return _wRolling;
            }
            set {
                Set(() => wRolling, ref _wRolling, value);

            }

        }

        private decimal _wICRAmount = 0;
        public decimal wICRAmount {
            get {
                return _wICRAmount;
            }
            set {
                Set(() => wICRAmount, ref _wICRAmount, value);
                wBalance = wAmount - wICRAmount;
            }

        }

        private string _wCardCode = "";
        public string wCardCode {
            get {
                return _wCardCode;
            }
            set {
                Set(() => wCardCode, ref _wCardCode, value);
            }

        }




        #endregion

        #region Function


        private async void SaveData() {
            IsBusy = true;
            try {




                //SetRollingCentreChipIRp _rp = await _repository.SetRollingCentreChipIAsync(rt);


                //if (_rp.ErrCode == 0) {
                //    PopupClose(true);
                //} else {
                //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                //}

            } finally {
                IsBusy = false;

            }
        }


        private async void LoadICR(string pBatchGuid, string pRefNo, string pSourceType) {

            try {

                GetRollingCenterSourceHistoryICR_RollingCardRt _rt = new GetRollingCenterSourceHistoryICR_RollingCardRt() {
                    pBatchGuid = pBatchGuid,
                    pRefNo = pRefNo,
                    pSourceType = pSourceType

                };

                GetRollingCenterSourceHistoryICR_RollingCardRp _a = await _repository.GetRollingCenterSourceHistoryICR_RollingCardAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {

                    GetRollingCenterSourceHistoryICR_RollingCardResult _rst = new GetRollingCenterSourceHistoryICR_RollingCardResult();
                    _rst = _a.wLst.FirstOrDefault();

                    wRefNo = _rst.wICRRefNo;
                    wAgentCName = _rst.wAgentCode_Display;
                    wAmount = _rst.wICRAmount;
                    wBalance = _rst.wICRAmount;
                    wCardCode = _rst.wCardCode;
                    wRolling = _rst.wAmount ?? 0;


                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success)
                __UpdateAuthRid = ((TransferCentreModel)pRtn).pTM.wAuthBy;
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private string Convert_10K(decimal? pvalue) {
            return ((decimal)new Amount10kConvertor().Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }
        #endregion




    }

}
