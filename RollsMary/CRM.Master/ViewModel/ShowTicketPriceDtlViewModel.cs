using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.OptionLst;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public class ShowTicketPriceDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShowTicketPriceDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private GetShowTicketPriceByShowIDResult __oldShowTicketPriceResult = new GetShowTicketPriceByShowIDResult { };
        private GetShowTicketPriceByShowIDResult __showTicketPriceResult;
        public GetShowTicketPriceByShowIDResult ShowTicketPriceResult {
            get { return __showTicketPriceResult ?? (__showTicketPriceResult = new GetShowTicketPriceByShowIDResult { }); }
            set { Set(() => ShowTicketPriceResult, ref __showTicketPriceResult, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public ShowTicketPriceDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SHOWTICKETPRICEDTL;
            ModuleTitle = "SHOWTICKETPRICEDTL";
            TitleName = Lang.wShowTicketPrice;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private void OnLoaded() {
            CurrencyLst = LookupLst.Get("CURRENCY");

            __oldShowTicketPriceResult = (GetShowTicketPriceByShowIDResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
            if (__oldShowTicketPriceResult != null) {
                ShowTicketPriceResult.RowID = __oldShowTicketPriceResult.RowID;
                ShowTicketPriceResult.wShowRid = __oldShowTicketPriceResult.wShowRid;
                ShowTicketPriceResult.wTicketType = __oldShowTicketPriceResult.wTicketType;
                ShowTicketPriceResult.wAmount = __oldShowTicketPriceResult.wAmount;
                ShowTicketPriceResult.wCost = __oldShowTicketPriceResult.wCost;
                ShowTicketPriceResult.wCurrCode = __oldShowTicketPriceResult.wCurrCode;
            }

            if (string.IsNullOrWhiteSpace(ShowTicketPriceResult.wCurrCode)) {
                ShowTicketPriceResult.wCurrCode = LoginInfo.wCurrCode.IsNull("HKD");
                __oldShowTicketPriceResult.wCurrCode = LoginInfo.wCurrCode.IsNull("HKD");
            }

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if ((string.IsNullOrWhiteSpace(ShowTicketPriceResult.wTicketType))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wTicketType));
                return false;
            } else if (ShowTicketPriceResult.wAmount < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAmount));
                return false;
            } else if (ShowTicketPriceResult.wCost < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCost));
                return false;
            } else if ((string.IsNullOrWhiteSpace(ShowTicketPriceResult.wCurrCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCurrency));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetShowTicketPriceRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetShowTicketPriceResult{
                            RowID = ShowTicketPriceResult.RowID,
                            wShowRid = ShowTicketPriceResult.wShowRid,
                            wTicketType = ShowTicketPriceResult.wTicketType,
                            wAmount = ShowTicketPriceResult.wAmount,
                            wCost = ShowTicketPriceResult.wCost,
                            wCurrCode = ShowTicketPriceResult.wCurrCode,
                            wUpdBy = pUpdBy
                        }
                    };
                    var _rp = await Task.Run(() => __repository.SetShowTicketPrice(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, string.Format("{0} - {1}", ParamIn.bActionType.ToString(), Lang.global_msgSuccess));

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wShowTicketPrice, ParamIn.bActionType.ToString(), _rp?.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wShowTicketPrice, ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareTicketPriceDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }
        #endregion

        #region PRIVATE FUNCTION
        private bool CompareTicketPriceDtl() {
            if (__oldShowTicketPriceResult.wAmount != ShowTicketPriceResult.wAmount)
                return true;
            else if (__oldShowTicketPriceResult.wCost != ShowTicketPriceResult.wCost)
                return true;
            else if (__oldShowTicketPriceResult.wCurrCode != ShowTicketPriceResult.wCurrCode)
                return true;
            else if (__oldShowTicketPriceResult.wShowRid != ShowTicketPriceResult.wShowRid)
                return true;
            else if (__oldShowTicketPriceResult.wTicketType != ShowTicketPriceResult.wTicketType)
                return true;

            return false;
        }
        #endregion
    }
}