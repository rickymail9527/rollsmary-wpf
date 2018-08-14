using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.TeleBet.ViewModel {
    public class PropsChipTranDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PropsChipTranDtlViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;
        #endregion private properties

        #region Constructor
        public PropsChipTranDtlViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        private GetPropsChipTranResult _PropsChipTranResult;
        public GetPropsChipTranResult PropsChipTranResult {
            get { return _PropsChipTranResult; }
            set { Set(() => PropsChipTranResult, ref _PropsChipTranResult, value); }
        }

        private long _wPropsChipTranRowID;
        public long wPropsChipTranRowID { get { return _wPropsChipTranRowID; } set { Set(() => wPropsChipTranRowID, ref _wPropsChipTranRowID, value); } }

        private string _wRemark;
        public string wRemark { get { return _wRemark; } set { Set(() => wRemark, ref _wRemark, value); } }

        private int _wCompNo;
        public int wCompNo { get { return _wCompNo; } set { Set(() => wCompNo, ref _wCompNo, value); } }

        private string _wCageCodeIn;
        public string wCageCodeIn { get { return _wCageCodeIn; } set { Set(() => wCageCodeIn, ref _wCageCodeIn, value); } }

        private DateTime _wDate = DateTime.Now;
        public DateTime wDate { get { return _wDate; } set { Set(() => wDate, ref _wDate, value); } }

        private char _wShift;
        public char wShift { get { return _wShift; } set { Set(() => wShift, ref _wShift, value); } }

        private List<RollComboModel> _RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && (q.wShowType == "" || q.wShowType == "B") && (q.wCurrCode != "CNY" || q.wCompNo == 30)).ToList();
        public List<RollComboModel> RollComboLst {
            get {
                bool isAllSelectRollModeComp = SysInfo.IsAllSelectRollModeComp();
                string wPlayType = isAllSelectRollModeComp ? "TEL" : string.Empty;

                return _RollComboLst.Where(w => w.wPlayType == wPlayType && ((wType != "TELEBET_CHIP") || w.wChipCode == "EB")).ToList();
            }
            set {
                Set(() => RollComboLst, ref _RollComboLst, value);
            }
        }

        private string _wRollCombo = "";// LoginInfo.wCurrCode + "|" + LoginInfo.wCurrCode;
        public string wRollCombo {
            get { return _wRollCombo; }
            set {
                Set(() => wRollCombo, ref _wRollCombo, value);

                if (RollComboLst.Where(q => q.wRollCombo == wRollCombo).Any()) {
                    SelectedRollCombo = RollComboLst.Where(q => q.wRollCombo == wRollCombo).FirstOrDefault();
                }
            }
        }

        private RollComboModel _SelectedRollCombo;
        public RollComboModel SelectedRollCombo {
            get { return _SelectedRollCombo; }
            set {
                Set(() => SelectedRollCombo, ref _SelectedRollCombo, value);
                if (value != null) {
                    wCurrCode = value.wCurrCode;
                    wChipCode = value.wChipCode;
                }
            }
        }

        private string _wChipCode;
        public string wChipCode { get { return _wChipCode; } set { Set(() => wChipCode, ref _wChipCode, value); } }

        private string _wCurrCode;
        public string wCurrCode { get { return _wCurrCode; } set { Set(() => wCurrCode, ref _wCurrCode, value); } }

        private string _wType = "TELEBET_CHIP";
        public string wType {
            get { return _wType; }
            set {
                Set(() => wType, ref _wType, value);
                RaisePropertyChanged("RollComboLst");
            }
        }

        private decimal _wAmount;
        public decimal wAmount { get { return _wAmount; } set { Set(() => wAmount, ref _wAmount, value); } }

        private bool _IsInsert;
        public bool wIsInsert { get { return _IsInsert; } set { Set(() => wIsInsert, ref _IsInsert, value); } }

        private string _wTranType = "CR";
        public string wTranType { get { return _wTranType; } set { Set(() => wTranType, ref _wTranType, value); } }

        public List<Share.Models.Option> CurrCodeSource { get { return Share.Global.OptionLst.CurrCodeLst.Options.Where(q => LoginInfo.wCurrCodeAvailable.Contains(q.Key)).ToList(); } }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PROPSCHIPTRANDTL;
            ModuleTitle = Lang.global_btnEdit + Lang.typePROPSCHIPTRANLST_Core;
            TitleName = Lang.global_btnEdit + Lang.typePROPSCHIPTRANLST_Core;

            base.Set_ViewModel();

        }

        public override void Preload() {
            if (PageActionType == ActionType.INSERT) {
                wIsInsert = true;
            } else {
                wIsInsert = false;
            }
            LoadData();

            base.Preload();
        }

        private void LoadData() {
            if (ParamIn.bData is GetPropsChipTranResult || wIsInsert) {

                PropsChipTranResult = ParamIn.bData as GetPropsChipTranResult;


                wCompNo = wIsInsert ? LoginInfo.wCompNo : PropsChipTranResult.wCompNo;
                wCageCodeIn = wIsInsert ? LoginInfo.wCageCodeIn : PropsChipTranResult.wCageCodeIn;
                wRollCombo = wIsInsert ? "" : PropsChipTranResult.wChipCode + "|" + PropsChipTranResult.wCurrCode;
                //wChipCode = wIsInsert ? LoginInfo.wChipCodeAvailable.Split(',')[0] : PropsChipTranResult.wChipCode;
                //wCurrCode = wIsInsert ? LoginInfo.wCurrCode : PropsChipTranResult.wCurrCode;
                wDate = wIsInsert ? DateTime.Now : PropsChipTranResult.wDate;
                wShift = wIsInsert ? '1' : PropsChipTranResult.wShift;
                wType = wIsInsert ? "TELEBET_CHIP" : PropsChipTranResult.wType;
                wAmount = wIsInsert ? 0 : PropsChipTranResult.wAmount;
                wRemark = wIsInsert ? string.Empty : PropsChipTranResult.wRemark;
                wTranType = wIsInsert ? "CR" : PropsChipTranResult.wTranType;

            }

        }

        public override void Run_CloseCommand(PopupResultType pResult) {
            base.Run_CloseCommand(pResult);
            CallFlow();
        }

        public override bool Before_SaveCommand() {
            if (wChipCode == null) {
                ShowMessage(DialogType.Caution, Lang.msgNeedValue + Lang.wChipCode);
                return false;
            }

            if (wCurrCode == null) {
                ShowMessage(DialogType.Caution, Lang.msgNeedValue + Lang.wCurrCode);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        private async void SaveData() {

            if (wIsInsert) {
                if (wAmount <= 0) {
                    ShowMessage(DialogType.Warning, Lang.global_msgErrAmountSmallerThanZero);
                    return;

                }
            }

            GetPropsChipTranResult rt = new GetPropsChipTranResult();
            rt.RowID = wIsInsert ? -1 : PropsChipTranResult.RowID;
            rt.wCompNo = wCompNo;
            rt.wCageCodeIn = wCageCodeIn;
            rt.wDate = wDate;
            rt.wCurDateTime = DateTime.Now;
            rt.wShift = wShift;
            rt.wChipCode = wChipCode;
            rt.wCurrCode = wCurrCode;
            rt.wType = wType;
            rt.wTranType = wTranType;
            rt.wAmount = wAmount;
            rt.wRemark = wRemark;
            rt.wUpdBy = base.UpdateUserRid ?? 0;
            rt.wUpdDt = DateTime.Now;
            //rt.wCompNo = PropsChipTranResult.wCompNo;
            //rt.wCageCodeIn = PropsChipTranResult.wCageCodeIn;
            //rt.wDate = PropsChipTranResult.wDate;
            //rt.wCurDateTime = DateTime.Now;
            //rt.wShift = PropsChipTranResult.wShift;
            //rt.wChipCode = PropsChipTranResult.wChipCode;
            //rt.wCurrCode = PropsChipTranResult.wCurrCode;
            //rt.wType = PropsChipTranResult.wType;
            //rt.wAmount = PropsChipTranResult.wAmount;
            //rt.wRemark = wRemark;
            //rt.wUpdBy = base.UpdateUserRid ?? 0;
            //rt.wUpdDt = DateTime.Now;

            SetPropsChipTranRp _rp = await _repository.SetPropsChipTran(rt, wIsInsert ? 'I' : 'U');


            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                wPropsChipTranRowID = _rp.wData;
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
            }


        }

        private void CallFlow() {
            if (IsFlow) {
                if (wType == "TELEBET_CHIP") {
                    Set_FlowPage(new FlowModel() {
                        bFunctionCd = FunctionCd,
                        bFlowCd = FlowCd,
                        bActionType = ActionType.EDIT,
                        pPropsChipRowID = wPropsChipTranRowID
                    }, !(PageActionType == ActionType.INSERT));
                }
            }
        }
    }


}
