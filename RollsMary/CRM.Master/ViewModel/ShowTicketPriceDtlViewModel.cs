using CRM.Master.MasterService;
using CRM.Master.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
namespace CRM.Master.ViewModel {
    public class ShowTicketPriceDtlViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcCreateDateVM != null) {
                __UcCreateDateVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShowTicketPriceDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        private UcDateViewModel __UcCreateDateVM;
        public UcDateViewModel UcCreateDateVM {
            get {
                if (__UcCreateDateVM == null) {
                    __UcCreateDateVM = new UcDateViewModel();
                    __UcCreateDateVM.IsShowYear = false;
                    __UcCreateDateVM.IsShowYearMth = false;
                    __UcCreateDateVM.IsShowDateText = false;
                    __UcCreateDateVM.IsShowDate = true;
                    __UcCreateDateVM.IsShowTime = true;
                }
                return __UcCreateDateVM;
            }
        }

        #region Constructor
        public ShowTicketPriceDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
            GetShowTicketPriceResultData = new GetShowTicketPriceByShowIDResult();
        }
        #endregion

        #region Private Properties
        private IMasterRepository __repository;
        private string __createdBy;
        private ObservableCollection<Option> _currencyLst;
        private GetShowTicketPriceByShowIDResult __getShowTicketPriceResultData;
        private GetShowTicketPriceByShowIDResult _oldShowTicketPriceByShowIDResult;
        #endregion

        #region Public Properties
        public string CreatedBy {
            get {
                return __createdBy;
            }
            set {
                Set(() => CreatedBy, ref __createdBy, value);
            }
        }
        public ObservableCollection<Option> CurrencyLst {
            get { return this._currencyLst; }
            set {
                Set(() => CurrencyLst, ref _currencyLst, value);
            }
        }
        public GetShowTicketPriceByShowIDResult GetShowTicketPriceResultData {
            get { return __getShowTicketPriceResultData; }
            set {
                Set(() => GetShowTicketPriceResultData, ref __getShowTicketPriceResultData, value);
            }
        }
        #endregion

        #region Public Function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SHOWTICKETPRICEDTL;
            ModuleTitle = "SHOWTICKETPRICEDTL";
            TitleName = Lang.ShowTic;
            base.Set_ViewModel();

        }
        public override void Preload() {
            CreatedBy = LoginInfo.wUserId;
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            _oldShowTicketPriceByShowIDResult = new GetShowTicketPriceByShowIDResult();
            CurrencyLst = Helper.Utils.GetLookupList("CURRENCY");
            GetShowTicketPriceByShowIDResult _showTicketPriceByShowIDResult = ParamIn.bData as GetShowTicketPriceByShowIDResult;
            _oldShowTicketPriceByShowIDResult = (GetShowTicketPriceByShowIDResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);

            if (_showTicketPriceByShowIDResult != null) {
                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    GetShowTicketPriceResultData.RowID = _showTicketPriceByShowIDResult.RowID;
                    GetShowTicketPriceResultData.wShowRid = _showTicketPriceByShowIDResult.wShowRid;
                    GetShowTicketPriceResultData.wTicketType = _showTicketPriceByShowIDResult.wTicketType;
                    GetShowTicketPriceResultData.wAmount = _showTicketPriceByShowIDResult.wAmount;
                    GetShowTicketPriceResultData.wCost = _showTicketPriceByShowIDResult.wCost;
                    GetShowTicketPriceResultData.wCurrCode = _showTicketPriceByShowIDResult.wCurrCode;
                    GetShowTicketPriceResultData.ActionType = "U";
                    GetShowTicketPriceResultData.wSeqNo = _showTicketPriceByShowIDResult.wSeqNo;
                    GetShowTicketPriceResultData.wCrtDt = _showTicketPriceByShowIDResult.wCrtDt;
                    GetShowTicketPriceResultData.wCrtBy = _showTicketPriceByShowIDResult.wCrtBy;
                    GetShowTicketPriceResultData.wUpdDt = _showTicketPriceByShowIDResult.wUpdDt;
                    GetShowTicketPriceResultData.wUpdBy = _showTicketPriceByShowIDResult.wUpdBy;
                    GetShowTicketPriceResultData.wCreatedByCName = _showTicketPriceByShowIDResult.wCreatedByCName;
                }
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    GetShowTicketPriceResultData.wShowRid = _showTicketPriceByShowIDResult.wShowRid;
                    GetShowTicketPriceResultData.wTicketType = _showTicketPriceByShowIDResult.wTicketType;
                    GetShowTicketPriceResultData.wAmount = _showTicketPriceByShowIDResult.wAmount;
                    GetShowTicketPriceResultData.wCost = _showTicketPriceByShowIDResult.wCost;
                    GetShowTicketPriceResultData.wCurrCode = LoginInfo.wCurrCode;
                    GetShowTicketPriceResultData.ActionType = "I";
                    GetShowTicketPriceResultData.wSeqNo = _showTicketPriceByShowIDResult.wSeqNo;
                    GetShowTicketPriceResultData.wCrtDt = _showTicketPriceByShowIDResult.wCrtDt;
                    GetShowTicketPriceResultData.wCrtBy = base.UpdateUserRid ?? 0;
                    GetShowTicketPriceResultData.wUpdDt = _showTicketPriceByShowIDResult.wUpdDt;
                    GetShowTicketPriceResultData.wUpdBy = _showTicketPriceByShowIDResult.wUpdBy;
                    GetShowTicketPriceResultData.wCreatedByCName = LoginInfo.wUserId;
                }
            }
            if (String.IsNullOrEmpty(GetShowTicketPriceResultData.wCurrCode)) {
                if (!string.IsNullOrEmpty(LoginInfo.wCurrCode))
                    GetShowTicketPriceResultData.wCurrCode = LoginInfo.wCurrCode;
                else
                    GetShowTicketPriceResultData.wCurrCode = "HKD";
            }
            _oldShowTicketPriceByShowIDResult.wCurrCode = GetShowTicketPriceResultData.wCurrCode;
            base.Preload();
        }

        private bool CompareTicketPriceDtl() {
            if (_oldShowTicketPriceByShowIDResult.wAmount != GetShowTicketPriceResultData.wAmount)
                return true;
            else if (_oldShowTicketPriceByShowIDResult.wCost != GetShowTicketPriceResultData.wCost)
                return true;
            else if (_oldShowTicketPriceByShowIDResult.wCurrCode != GetShowTicketPriceResultData.wCurrCode)
                return true;
            else if (_oldShowTicketPriceByShowIDResult.wSeqNo != GetShowTicketPriceResultData.wSeqNo)
                return true;
            else if (_oldShowTicketPriceByShowIDResult.wShowRid != GetShowTicketPriceResultData.wShowRid)
                return true;
            else if (_oldShowTicketPriceByShowIDResult.wTicketType != GetShowTicketPriceResultData.wTicketType)
                return true;

            return false;
        }
        #endregion

        #region SaveCommand
        public override void Run_SaveCommand() {
            ParamIn.bData = GetShowTicketPriceResultData;
            ParamOut = ParamIn;
            base.Run_SaveCommand();
            Run_CloseCommand();
        }
        #endregion

        #region before_Save
        public override bool Before_SaveCommand() {
            if ((string.IsNullOrEmpty(GetShowTicketPriceResultData.wTicketType))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShow, " " + Lang.wTicketType)));
                return false;
            } else if (GetShowTicketPriceResultData.wAmount < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShow, " " + Lang.wAmount)));
                return false;
            } else if (GetShowTicketPriceResultData.wCost < 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShow, " " + Lang.wCost)));
                return false;
            } else if ((string.IsNullOrEmpty(GetShowTicketPriceResultData.wCurrCode))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wShow, " " + Lang.wCurrency)));
                return false;
            }
            return base.Before_SaveCommand();
        }
        #endregion

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                GetShowTicketPriceResultData = new GetShowTicketPriceByShowIDResult();
            }

            base.Run_ResetCommand();
        }
        #endregion

        #region CloseCommand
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
    }
}