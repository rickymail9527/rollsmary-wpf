using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    /// <summary>
    /// 月結-->贈送積分管理
    /// </summary>
    public class BonusPointsDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BonusPointsDtlViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository _repository;
        #endregion

        #region Constructor
        public BonusPointsDtlViewModel(ISettlementRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private GetBonusPoints_ByRowIDResult _BonusPoints_ByRowIDResult;
        public GetBonusPoints_ByRowIDResult BonusPoints_ByRowIDResult {
            get { return _BonusPoints_ByRowIDResult; }
            set { Set(() => BonusPoints_ByRowIDResult, ref _BonusPoints_ByRowIDResult, value); }
        }

        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get {
                if (__ucAgentCdVM == null) {
                    __ucAgentCdVM = new UcAgentViewModel() { wAgentCodeText = Lang.txtAgentCode };
                }
                return __ucAgentCdVM;
            }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }

        private UcDateViewModel __ucDateVM;
        public UcDateViewModel UcDateVM {
            get {
                if (__ucDateVM == null) {
                    __ucDateVM = new UcDateViewModel() { IsShowYearMth = true };
                }
                return __ucDateVM;
            }
            set { Set(() => UcDateVM, ref __ucDateVM, value); }
        }

        private bool _HasChanged = false;

        //這裡考慮到前臺顯示空，不顯示0，所以不直接綁定到前臺
        private decimal? _TxtLineRolling;
        public decimal? TxtLineRolling {
            get { return _TxtLineRolling; }
            set { Set(() => TxtLineRolling, ref _TxtLineRolling, value); }
        }

        private decimal? _TxtPoints;
        public decimal? TxtPoints {
            get { return _TxtPoints; }
            set { Set(() => TxtPoints, ref _TxtPoints, value); }
        }

        private int? _TxtExpired;
        public int? TxtExpired {
            get { return _TxtExpired; }
            set { Set(() => TxtExpired, ref _TxtExpired, value); }
        }

        private bool _IsEnabled = true;
        public bool IsEnabled {
            get { return _IsEnabled; }
            set { Set(() => IsEnabled, ref _IsEnabled, value); }
        }
        #endregion

        #region ICommand
        //Grid Command
        private ICommand _TxtBoxLostFocusCommand;
        public ICommand TxtBoxLostFocusCommand {
            get {
                if (_TxtBoxLostFocusCommand == null) {
                    _TxtBoxLostFocusCommand = new RelayCommand<object>((param) => OnTxtBoxData(param));
                }
                return _TxtBoxLostFocusCommand;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BONUSPOINTSDTL;
            //@@ModuleTitle = Lang.typeBONUSPOINTSLST_Core;
            SetDtlTitleName(Lang.typeBONUSPOINTSLST_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcAgentCdVM.wAgentCode) || TxtPoints == null || TxtExpired == null) {
                ShowMessage(DialogType.Caution, Lang.msgInfoPlsInput + Lang.txtBonusPoints + ", " + Lang.wExpireMth + ", " + Lang.txtSettingName);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion

        #region private function
        private async void LoadData() {
            GetBonusPoints_ByRowIDRp _c = await _repository.GetBonusPoints_ByRowID((ParamIn == null) ? -1 : ((EditSettleItemMessage)ParamIn).RowId);
            if (_c.msg == "OK") {
                BonusPoints_ByRowIDResult = _c.wLst;
                if (BonusPoints_ByRowIDResult != null) {
                    UcAgentCdVM.wIsEnabled = false;
                    UcAgentCdVM.wAgentCodeIn = BonusPoints_ByRowIDResult.wAgentCodeIn;
                    TxtExpired = BonusPoints_ByRowIDResult.wExpired;
                    TxtPoints = BonusPoints_ByRowIDResult.wPoints;
                    if (BonusPoints_ByRowIDResult.wLineRolling == 0)
                        TxtLineRolling = null;
                    else
                        TxtLineRolling = BonusPoints_ByRowIDResult.wLineRolling;
                    UcDateVM.wYearMth = BonusPoints_ByRowIDResult.wYearMth;
                    UcDateVM.wIsEnabled = false;
                    IsEnabled = false;


                } else {
                    UcDateVM.wYearMth = LoginInfo.wYearMth;
                    BonusPoints_ByRowIDResult = new GetBonusPoints_ByRowIDResult() {
                        wAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                        wCompNo = LoginInfo.wCompNo,
                        wYearMth = UcDateVM.wYearMth,
                        wCurDateTime = DateTime.UtcNow.AddHours(8),
                        wLineGrp = string.Empty,
                        wUpdBy = LoginInfo.wUserRid ?? 0,
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wAgentCode = UcAgentCdVM.wAgentCode,
                        wSettlePoints = 0
                    };
                    TxtExpired = null;
                    TxtLineRolling = null;
                    TxtPoints = null;
                    //UcAgentCdVM.IsReadOnly = true;
                    UcAgentCdVM.IsShowAgentRemark = true;//base old system
                    Set_CommandEnable(CommandLst.DelCommand, false);
                }

                BonusPoints_ByRowIDResult.PropertyChanged += BonusPoints_ByRowIDResult_PropertyChanged;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
            }
        }

        private async void SaveData(char? bActionType = null) {
            BonusPoints_ByRowIDResult.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            BonusPoints_ByRowIDResult.wAgentCode = UcAgentCdVM.wAgentCode;
            BonusPoints_ByRowIDResult.wYearMth = UcDateVM.wYearMth;
            BonusPoints_ByRowIDResult.wLineRolling = TxtLineRolling ?? 0;
            BonusPoints_ByRowIDResult.wExpired = TxtExpired ?? 0;
            BonusPoints_ByRowIDResult.wPoints = TxtPoints ?? 0;
            if (_HasChanged) {
                BonusPoints_ByRowIDResult.wUpdBy = base.UpdateUserRid ?? 0;
                BonusPoints_ByRowIDResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            }
            SetBaseRp _rtn = await _repository.SetBonusPoints(new List<GetBonusPoints_ByRowIDResult>() { BonusPoints_ByRowIDResult }, bActionType == null ? ((EditSettleItemMessage)ParamIn).pActionType : bActionType.Value);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }
        private void BonusPoints_ByRowIDResult_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (_HasChanged == false)
                _HasChanged = true;
        }

        private void OnTxtBoxData(object pRecord) {
            if (TxtPoints == 0)
                TxtPoints = null;
        }
        #endregion
    }
}
