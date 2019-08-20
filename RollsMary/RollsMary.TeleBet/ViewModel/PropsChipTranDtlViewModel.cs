using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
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

        //if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") == "Y"
        //2019-02-25 OP#25666 IS_ENABLE_SCMV3="ON"時才出現遊戲類等新功能， 否則Live上線時照舊（不Update SP & Data時不影響原來的）
        private bool __IsEnableSCMv3 = false;
        public bool IsEnableSCMv3 {
            get { return __IsEnableSCMv3; }
            set { Set(() => IsEnableSCMv3, ref __IsEnableSCMv3, value); }
        }
        //好E投場館 也是只有 卡卡灣, 晨2, 柬埔寨西港,OKADA,2019-05-03 好E投加多一個場館:柬埔寨西港(CompNo = 54)
        //2019-08-20 15:12:55  UE系統2019-08-22 晨麗1(33)  加好運來(好E投), 要處理出柴, 櫃數表  (EB:好運來碼)
        private const string __showEBListCompList = "30,33,34,43,54";

        private List<Option> __CompEPlayTypeLst = (__showEBListCompList.Contains(LoginInfo.wCompNo.ToString())) ? EPlayTypeLst.Options : EPlayTypeLst.Options_TB;
        public List<Option> CompEPlayTypeLst {
            get {
                return __CompEPlayTypeLst;
            }
        }


        private List<RollComboModel> _RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && (q.wShowType == "" || q.wShowType == "B") && (q.wCurrCode != "CNY" || q.wCompNo == 30)).ToList();
        public List<RollComboModel> RollComboLst {
            get {
                bool isAllSelectRollModeComp = SysInfo.IsAllSelectRollModeComp();
                string wPlayType = isAllSelectRollModeComp ? "TEL" : string.Empty;

                //2019-02-23 ,OP#25666 晨麗1 和 晨麗2 只顯示 E城碼
                if ((LoginInfo.wCompNo == 33 || LoginInfo.wCompNo == 34) && Share.Global.SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") == "Y") {
                    //2019-08-20 15:12:55  UE系統2019-08-22 晨麗1(33)  加好運來(好E投), 要處理出柴, 櫃數表  (NEB:好運來碼)
                    if (LoginInfo.wCompNo == 33) {
                        return   _RollComboLst.Where(w => w.wPlayType == wPlayType && w.wShowType != "" && (w.wChipCode == "EC"|| w.wChipCode == "NEB")).ToList();
                    }
                    return _RollComboLst.Where(w => w.wPlayType == wPlayType && w.wChipCode == "EC").ToList();
                } else if (LoginInfo.wCompNo == 30) {
                    //排除重複 wChipCode
                    return _RollComboLst.Where(w => w.wPlayType == wPlayType && (w.wShowType != "" || (w.wChipCode != "TB" && w.wChipCode != "NEB"))).ToList();
                }

                return _RollComboLst.Where(w => w.wPlayType == wPlayType).ToList();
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

        private string _wEPlayType = "TB";
        public string wEPlayType {
            get { return _wEPlayType; }
            set {

                Set(() => wEPlayType, ref _wEPlayType, value);
                //OP#25666  自動選擇出碼類
                if (wIsInsert) {
                    autoSelectRollCombo();
                }
            }

        }

        public List<Share.Models.Option> CurrCodeSource { get { return Share.Global.OptionLst.CurrCodeLst.Options.Where(q => LoginInfo.wCurrCodeAvailable.Contains(q.Key)).ToList(); } }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PROPSCHIPTRANDTL;
            ModuleTitle = Lang.global_btnEdit + Lang.typePROPSCHIPTRANLST_Core;
            TitleName = Lang.global_btnEdit + Lang.typePROPSCHIPTRANLST_Core;

            base.Set_ViewModel();

        }

        public override void Preload() {
            //2019-02-25 OP#25666 IS_ENABLE_SCMV3="ON"時才出現遊戲類等新功能， 否則Live上線時照舊（不Update SP & Data時不影響原來的）
            IsEnableSCMv3 = (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") == "Y") ? true : false;

            //SCM_V3 OFF時，wEPlayType設置爲Empty 
            if (!IsEnableSCMv3) {
                wEPlayType = "";
            }



            if (PageActionType == ActionType.INSERT) {
                wIsInsert = true;
            } else {
                wIsInsert = false;
            }
            LoadData();

            base.Preload();
        }

        //OP#25666  自動選擇出碼類

        private void autoSelectRollCombo() {
            if (IsEnableSCMv3) {
                string _selectChipCode = "NEB";
                if (_wEPlayType == "TB") {
                    if (LoginInfo.wCompNo == 51) {
                        _selectChipCode = "HKDCNYB";
                    } else {
                        _selectChipCode = "TB";
                    }
                    //好運來(好E投)s
                    //2019-08-20 15:12:55  UE系統2019-08-22 晨麗1(33)  加好運來(好E投), 要處理出柴, 櫃數表  (NEB:好運來碼)
                    if (LoginInfo.wCompNo == 33) {
                        _selectChipCode = "EC";
                    }
                }

                if (LoginInfo.wCompNo == 34 || LoginInfo.wCompNo == 54) {
                    _selectChipCode = "EC";
                }



                //2019-04-24  看LIVE 的DATA... 除了卡卡灣是CNY 其他都是HKD
                //所以作出修改, 所有場都是HKD, 除了卡卡灣是CNY 
                string _defaultCurrCode = "HKD";
                if (LoginInfo.wCompNo == 30) { //"30"爲卡卡灣
                    _defaultCurrCode = "CNY";
                }
                RollComboModel _select = null;
                if (RollComboLst.Where(s => s.wChipCode == _selectChipCode && s.wCurrCode == _defaultCurrCode).Count() > 0) {
                    _select = RollComboLst.Where(s => s.wChipCode == _selectChipCode && s.wCurrCode == _defaultCurrCode).FirstOrDefault();
                } else {
                    _select = RollComboLst.Where(s => s.wChipCode == _selectChipCode).FirstOrDefault();

                }

                if (_select != null) {
                    wRollCombo = _select.wRollCombo;
                }



            }


        }

        private void LoadData() {
            if (ParamIn.bData is GetPropsChipTranResult || wIsInsert) {

                PropsChipTranResult = ParamIn.bData as GetPropsChipTranResult;


                wCompNo = wIsInsert ? LoginInfo.wCompNo : PropsChipTranResult.wCompNo;
                wCageCodeIn = wIsInsert ? LoginInfo.wCageCodeIn : PropsChipTranResult.wCageCodeIn;
                wRollCombo = wIsInsert ? "" : PropsChipTranResult.wChipCode + "|" + PropsChipTranResult.wCurrCode;
                //wChipCode = wIsInsert ? LoginInfo.wChipCodeAvailable.Split(',')[0] : PropsChipTranResult.wChipCode;
                //wCurrCode = wIsInsert ? LoginInfo.wCurrCode : PropsChipTranResult.wCurrCode;
                wDate = wIsInsert ? (LoginInfo.wInputDate ?? DateTime.Now) : PropsChipTranResult.wDate;
                wShift = wIsInsert ? LoginInfo.wInputShift[0] : PropsChipTranResult.wShift;
                wType = wIsInsert ? "TELEBET_CHIP" : PropsChipTranResult.wType;
                wAmount = wIsInsert ? 0 : PropsChipTranResult.wAmount;
                wRemark = wIsInsert ? string.Empty : PropsChipTranResult.wRemark;
                wTranType = wIsInsert ? "CR" : PropsChipTranResult.wTranType;
                wEPlayType = wIsInsert ? (IsEnableSCMv3 ? "TB" : "") : PropsChipTranResult.wEPlayType;

                if (wIsInsert) {
                    autoSelectRollCombo();
                }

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
            rt.wResponseStatus = wIsInsert ? 'I' : PropsChipTranResult.wResponseStatus;
            rt.wCompNo = wCompNo;
            rt.wCageCodeIn = wCageCodeIn;
            rt.wDate = wDate;
            rt.wCurDateTime = DateTime.Now;
            rt.wShift = wShift;
            rt.wChipCode = wChipCode;
            rt.wCurrCode = wCurrCode;
            rt.wType = wType;
            rt.wTranType = wTranType;
            rt.wEPlayType = wEPlayType;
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
