using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Model;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System;
using System.Linq;

namespace RollsMary.TeleBet.ViewModel {
    public class SCMv3TelebetAdjustRollingViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_UcCompanyVM != null) {
                _UcCompanyVM.Cleanup();
            }

            if (__ucAgentCdVM != null) {
                __ucAgentCdVM.Cleanup();
            }

            if (_UcDateShiftVM != null) {
                _UcDateShiftVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SCMv3TelebetAdjustRollingViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository __repository;
        private bool __confirmSave = false;
        private string __defaultAgentCodeIn = string.Empty;
        #endregion private properties

        #region Constructor
        public SCMv3TelebetAdjustRollingViewModel(ITelebetRepository pRepository) {
            __repository = pRepository;
        }


        #endregion

        #region getters and setters
        private UcCompanyViewModel _UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                    _UcCompanyVM.IsShowComp = true;
                }
                return _UcCompanyVM;
            }
        }

        private UcDateShiftViewModel _UcDateShiftVM;

        public UcDateShiftViewModel UcDateShiftVM {
            get {
                if (_UcDateShiftVM == null) {
                    _UcDateShiftVM = new UcDateShiftViewModel();
                    _UcDateShiftVM.wShift = LoginInfo.wInputShift;
                    _UcDateShiftVM.wDate = LoginInfo.wInputDate;
                }
                return _UcDateShiftVM;
            }
        }

        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get {
                if (__ucAgentCdVM == null) {
                    __ucAgentCdVM = new UcAgentViewModel(this.FunctionCd);
                }
                return __ucAgentCdVM;
            }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }

        private decimal? _RollingAmt;
        public decimal? RollingAmt {
            get {
                return _RollingAmt;
            }
            set { Set(() => RollingAmt, ref _RollingAmt, value); }
        }

        private long? _AdmissionID;
        public long? AdmissionID {
            get {
                return _AdmissionID;
            }
            set { Set(() => AdmissionID, ref _AdmissionID, value); }
        }

        //OP#24353,2019-03-11 由於每個場每個玩法的CHIPCODE 都不一樣,增加籌碼
        private string _ChipCode;
        public string ChipCode {
            get {
                return _ChipCode;
            }
            set { Set(() => ChipCode, ref _ChipCode, value); }
        }

        #endregion

        #region public functions
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SCMV3TELEBETADJUSTROLLING;
            ModuleTitle = Lang.typeSCMV3TELEBETADJUSTROLLING_Core;
            TitleName = Lang.typeSCMV3TELEBETADJUSTROLLING_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            __defaultAgentCodeIn = SysInfo.GetLoginInfoSysParam("TELEBET_ADJUST_RILLING_DEFAULT_AGENT", "");
            ResetData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (UcDateShiftVM.wDate == null) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.wDate);
                return false;
            }

            if (string.IsNullOrEmpty(UcAgentCdVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.wAgentCodeIn);
                return false;
            }

            if ((RollingAmt ?? 0) == 0) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.wAmount);
                return false;
            }

            if ((AdmissionID ?? 0) == 0) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.txtSession);
                return false;
            }

            if (string.IsNullOrWhiteSpace(ChipCode)) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.wChipCode);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {

            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_ResetCommand() {
            ResetData();
            base.Run_ResetCommand();
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == ViewModelCode.POPUPSCMV3TELEBETADJUSTROLLINGCONFIRM && pRtnType == PopupResultType.Success) {
                __confirmSave = true;
            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        #endregion

        #region private

        private async void SaveData() {
            try {
                Set_CommandEnable(CommandLst.SaveCommand, false);
                IsBusy = true;

                GetTelebetTranList_ByAdmissionIDRt _getRt = new GetTelebetTranList_ByAdmissionIDRt();
                _getRt.pAdmissionID = AdmissionID ?? 0;

                GetTelebetTranList_ByAdmissionIDRp _getRp = new GetTelebetTranList_ByAdmissionIDRp();
                _getRp = await __repository.GetTelebetTranList_ByAdmissionIDAsync(_getRt);

                if (_getRp.wRecordCount > 0 && _getRp.msg == "OK") {
                    GetTelebetTranList_ByAdmissionIDResult _result = _getRp.wLst.FirstOrDefault();

                    CreatePopup(typeof(View.Popup.PopupSCMv3TelebetAdjustRollingConfirmView), typeof(View.Popup.PopupSCMv3TelebetAdjustRollingConfirmView).Name, new SCMv3TelebetAdjustRollingConfirmModel() {
                        wCompCName = UcCompanyVM.wCompCName,
                        wDate = UcDateShiftVM.wDate,
                        wShift = UcDateShiftVM.wShift,
                        wAgentCode_Display = UcAgentCdVM.wAgentCode_DisPlay,
                        wAgentCName = UcAgentCdVM.wAgentCName,
                        wAdmissionID = AdmissionID,
                        wChipType = (_result.Ratio == 0 ? "A" : "B"),
                        wCurrCode = _result.CurrCode,
                        wRollingAmt = RollingAmt
                    });

                    if (__confirmSave) {
                        SetProcessTelebetAdjustRollingRt _setRt = new SetProcessTelebetAdjustRollingRt();
                        _setRt.pCompNo = UcCompanyVM.wCompNo;
                        _setRt.pCageCodeIn = UcCompanyVM.wCageCodeIn;
                        _setRt.pAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
                        _setRt.pDate = UcDateShiftVM.wDate;
                        _setRt.pShift = Convert.ToChar(UcDateShiftVM.wShift);
                        _setRt.pRollingAmt = RollingAmt ?? 0;
                        _setRt.pAdmissionID = AdmissionID ?? 0;
                        _setRt.bMainCompNo = LoginInfo.wCompMainNo;
                        _setRt.pChipCode = ChipCode;

                        SetProcessTelebetAdjustRollingRp _setRp = await __repository.SetProcessTelebetAdjustRollingAsync(_setRt);
                        if (_setRp.msg == "OK") {
                            ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                            ResetData();
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _setRp.msg);
                        }
                    }

                } else {
                    ShowMessage(DialogType.Caution, Lang.global_msgAdmissionIDNotExists);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
            } finally {
                __confirmSave = false;
                IsBusy = false;
                Set_CommandEnable(CommandLst.SaveCommand, true);
            }
        }

        private void ResetData() {
            if (UcCompanyVM.wCompNo != LoginInfo.wCompNo) {
                UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            }

            if (UcDateShiftVM.wShift != LoginInfo.wInputShift) {
                UcDateShiftVM.wShift = LoginInfo.wInputShift;
            }

            if (UcDateShiftVM.wDate != LoginInfo.wInputDate) {
                UcDateShiftVM.wDate = LoginInfo.wInputDate;
            }

            if (UcAgentCdVM.wAgentCodeIn != __defaultAgentCodeIn) {
                UcAgentCdVM.wAgentCodeIn = __defaultAgentCodeIn;
            }

            RollingAmt = null;
            AdmissionID = null;
            ChipCode = null;
        }
        #endregion
    }
}
