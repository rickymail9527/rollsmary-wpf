using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel.Popup {

    public class PopupPayCommOpenTranRequestViewModel : ViewModelBase {
        private bool __isCentralLogin = false;
        private ISettlementRepository __repository;

        private string __agentCodeIn;
        public string AgentCodeIn {
            get { return __agentCodeIn; }
            set { Set(() => AgentCodeIn, ref __agentCodeIn, value); }
        }

        private string __cageCodeIn;
        public string CageCodeIn {
            get { return __cageCodeIn; }
            set { Set(() => CageCodeIn, ref __cageCodeIn, value); }
        }

        private int? __compNo;
        public int? CompNo {
            get { return __compNo; }
            set { Set(() => CompNo, ref __compNo, value); }
        }

        private ICommand __printCommand;
        public ICommand PrintCommand {
            get {
                if (__printCommand == null) {
                    __printCommand = new RelayCommand<object>((param) => Print(param));
                }
                return __printCommand;
            }
        }

        private GetSettleTranForOpenTranRequestResult __selectedSettleTranForOpenTranRequestData;
        public GetSettleTranForOpenTranRequestResult SelectedSettleTranForOpenTranRequestData {
            get { return __selectedSettleTranForOpenTranRequestData; }
            set { Set(() => SelectedSettleTranForOpenTranRequestData, ref __selectedSettleTranForOpenTranRequestData, value); }
        }

        private SettleRemarkComplexDtlViewModel __settleRemarkComplexDtlVM;
        public SettleRemarkComplexDtlViewModel SettleRemarkComplexDtlVM {
            get { return __settleRemarkComplexDtlVM; }
            set { Set(() => SettleRemarkComplexDtlVM, ref __settleRemarkComplexDtlVM, value); }
        }

        private DataList<GetSettleTranForOpenTranRequestResult> __settleTranForOpenTranRequestLst;
        public DataList<GetSettleTranForOpenTranRequestResult> SettleTranForOpenTranRequestLst {
            get { return __settleTranForOpenTranRequestLst; }
            set { Set(() => SettleTranForOpenTranRequestLst, ref __settleTranForOpenTranRequestLst, value); }
        }

        public PopupPayCommOpenTranRequestViewModel(ISettlementRepository pRepository) {
            __repository = pRepository;
        }

        private async Task GetSettleTranForOpenTranRequest() {
            string _yearMthFrom = LoginInfo.wInputDate.Value.AddMonths(__isCentralLogin ? -3 : -6).ToString(ConstantString.STR_DATE_YEARMTH);
            string _yearMthTo = LoginInfo.wInputDate.Value.AddMonths(-1).ToString(ConstantString.STR_DATE_YEARMTH);

            IsBusy = true;
            try {
                GetSettleTranForOpenTranRequestRt _rt = new GetSettleTranForOpenTranRequestRt() {
                    pAgentCodeIn = AgentCodeIn,
                    pYearMthFrom = _yearMthFrom,
                    pYearMthTo = _yearMthTo,
                    pPaidCompNo = CompNo,
                    pPaidCageCodeIn = CageCodeIn
                };
                GetSettleTranForOpenTranRequestRp _rp = await __repository.GetSettleTranForOpenTranRequest(_rt);

                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    SettleTranForOpenTranRequestLst = new DataList<GetSettleTranForOpenTranRequestResult>(_rp.wLst);
                } else {
                    if (SettleTranForOpenTranRequestLst != null) {
                        SettleTranForOpenTranRequestLst.Clear();
                        SelectedSettleTranForOpenTranRequestData = null;
                    }
                    ShowMessage(DialogType.Caution, Lang.global_msgNoRecord);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void Print(object param) {
            if (param != null && param is GetSettleTranForOpenTranRequestResult) {
                var _rtn = await __repository.GetAgentSummary_IOUStatus((param as GetSettleTranForOpenTranRequestResult).wAgentCodeIn, "N");
                if (_rtn.msg == "OK") {
                    decimal _IOUExpireAmount = (decimal)(_rtn.wLst.Where(q => q.wTranType == "").FirstOrDefault().wIOUExpireAmount ?? 0);

                    SettleRemarkComplexDtlVM = new SettleRemarkComplexDtlViewModel(__repository);
                    SettleRemarkComplexDtlVM.ParamIn = new SettleRemarkComplexModel {
                        bActionType = ActionType.EDIT,
                        bFunctionCd = this.FunctionCd,
                        AgentCodeIn = (param as GetSettleTranForOpenTranRequestResult).wAgentCodeIn,
                        RecByCName = !string.IsNullOrEmpty((param as GetSettleTranForOpenTranRequestResult).wRecByCName) ? (param as GetSettleTranForOpenTranRequestResult).wRecByCName : string.Empty,
                        Remark = !string.IsNullOrEmpty((param as GetSettleTranForOpenTranRequestResult).wRemark) ? (param as GetSettleTranForOpenTranRequestResult).wRemark : string.Empty,
                        LocationGrp = "",
                        UpdByUserRid = LoginInfo.wUserRid.Value,
                        Commission = (param as GetSettleTranForOpenTranRequestResult).wRealCommissionCutoffHKD ?? 0,
                        IOUExpireAmount = _IOUExpireAmount,
                        IsCentralLogin = __isCentralLogin,
                        YearMth = (param as GetSettleTranForOpenTranRequestResult).wYearMth,
                        Guid = (param as GetSettleTranForOpenTranRequestResult).wGuid
                    };
                    SettleRemarkComplexDtlVM.Preload();
                }
            }
        }

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__settleRemarkComplexDtlVM != null) {
                __settleRemarkComplexDtlVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupPayCommOpenTranRequestViewModel>(TypeKey);
        }

        public override void Preload() {
            __isCentralLogin = (LoginInfo.wCompNo.ToString() == SysInfo.GetLoginInfoCtrlParam("CENTRALCAGE_ID")) ? true : false;

            if (ParamIn != null) {
                AgentCodeIn = ParamIn.bAgentCodeIn;
                CompNo = ParamIn.bCompNo;
                CageCodeIn = ParamIn.bCageCodeIn;
            }

            base.Preload();
        }

        public override void Set_ViewModel() {
            FunctionCd = Share.Global.Constants.ViewModelCode.POPUPPAYCOMMOPENTRANREQUEST;
            TitleName = Lang.typePopupPayCommOpenTranRequest_Core;
            base.Set_ViewModel();
        }
    }
}