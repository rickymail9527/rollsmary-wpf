using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System;

namespace RollsMary.TeleBet.ViewModel {
    /// <summary>
    /// 
    /// </summary>
    public class TelebetRollingSettleProcessViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TelebetRollingSettleProcessViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;
        #endregion private properties

        #region Constructor
        public TelebetRollingSettleProcessViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region getters and setters
        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowYearMth = false;
                    _UcDateVM.IsShowDate = true;
                    _UcDateVM.wDate = DateTime.Now.Date.AddDays(-1);
                }
                return _UcDateVM;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TELEBETROLLINGSETTLEPROCESS;
            SetDtlTitleName(Lang.global_PopUpTelebetRollingSettleProcess);
            base.Set_ViewModel();
        }
        public override void Preload() {
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (UcDateVM.wDate == null) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.wDate);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            SetProcessTelebetRollingSettleRt _rt = new SetProcessTelebetRollingSettleRt() {
                pDate = UcDateVM.wDate ?? DateTime.Now,
                pUpdateUserRid = UpdateUserRid ?? 0
            };

            var _rtn = await _repository.SetProcessTelebetRollingSettle(_rt);

            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + Environment.NewLine + Lang.ResourceManager.GetString(_rtn.msg, System.Threading.Thread.CurrentThread.CurrentUICulture));
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region private function
        #endregion
    }
}
