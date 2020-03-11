using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Place.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;

namespace RollsMary.Place.ViewModel {

    public class TableTranDtlViewModel : Base.ViewModel.ViewModelBase {


        public override void Cleanup() {
            TableDtlData = null;
            UcAgentCodeVM.Reset();
            Messenger.Default.Unregister(this);
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TableTranDtlViewModel>(TypeKey);
        }

        #region private properties

        private IPlaceRepository __repository;

        #endregion private properties

        #region public functions

        public TableTranDtlViewModel(IPlaceRepository pRepository) {
            __repository = pRepository;
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            if (pRtnType == PopupResultType.Success) {
                if (pRtn != null && pRtn.bData != null && TableDtlData != null) {
                    TableDtlData.wCustName = (pRtn.bData as string);
                }
            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TABLETRANDTL;
            ModuleTitle = Lang.typeTABLETRANDTL_Core; ;
            TitleName = Lang.typeTABLETRANDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            switch (PageActionType) {
                case ActionType.INSERT:
                    if (ParamIn.bData is GetTableResult) {
                        var _obj = ParamIn.bData as GetTableResult;
                        TableDtlData = new GetTableDtl_ByRowIdResult() {
                            wCompNo = LoginInfo.wCompNo,
                            wTableCName = _obj.wTableCName,
                            wTableCodeIn = _obj.wTableCodeIn,
                            wStatus = "O",
                            wCurrCode = LoginInfo.wCurrCode,
                            wBookDateTime = DateTime.UtcNow.AddHours(8),
                            wType = "BOOK"
                        };
                    }

                    Set_CommandEnable(CommandLst.DelCommand, false);
                    break;

                case ActionType.EDIT:
                    if (ParamIn.bData is GetTableDtl_ByTableCodeInResult) {
                        var _obj = ParamIn.bData as GetTableDtl_ByTableCodeInResult;
                        LoadData(_obj.RowID);
                    }
                    break;
            }

            base.Preload();

        }

        public override void Run_SaveCommand() {
            base.Run_SaveCommand();
            SaveData();
        }

        public override void Run_DelCommand() {
            base.Run_DelCommand();
            DeleteData();
        }

        public override bool Before_SaveCommand() {
            if (TableDtlData == null) return false;
            if (string.IsNullOrWhiteSpace(UcAgentCodeVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Information, Lang.txtMsgInfoPlsInput + Lang.wAgent);
                return false;
            }
            TableDtlData.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
            TableDtlData.wCurDateTime = DateTime.UtcNow.AddHours(8);
            //TableDtlData.wUpdBy = LoginInfo.wUserRid;
            TableDtlData.wUpdDt = DateTime.UtcNow.AddHours(8);

            //TableDtlData.wInDateTime = TableDtlData.wBookDateTime ?? DateTime.UtcNow.AddHours(8);
            //TableDtlData.wFxRate =
            //return false;
            return base.Before_SaveCommand();
        }


        #endregion public functions

        #region ICommand

        private RelayCommand __LookupCustomerCommand;

        public RelayCommand LookupCustomerCommand {
            get {
                if (__LookupCustomerCommand == null) {
                    __LookupCustomerCommand = new RelayCommand(() => LookupCustomer());
                }
                return __LookupCustomerCommand;
            }
        }

        #endregion ICommand

        #region Data Binding

        private UcAgentViewModel __ucAgentCodeVM;

        public UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (__ucAgentCodeVM == null) {
                    __ucAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                }
                return __ucAgentCodeVM;
            }
        }

        private GetTableDtl_ByRowIdResult __TableDtlData;

        public GetTableDtl_ByRowIdResult TableDtlData {
            get { return __TableDtlData; }
            set {
                Set(() => TableDtlData, ref __TableDtlData, value);
            }
        }

        #endregion Data Binding

        #region private functions

        private void LookupCustomer() {
            if (UcAgentCodeVM.AgentData != null && !string.IsNullOrWhiteSpace(UcAgentCodeVM.wAgentCodeIn)) {

                CreatePopup(typeof(LookupCustomerView), "", new ModelBase() { bData = UcAgentCodeVM.wAgentCodeIn }, true);

            }
        }

        private async void LoadData(long rowid) {
            IsBusy = true;

            GetTableDtl_ByRowIdRp _rp = await __repository.GetTableDtl_ByRowId(rowid);
            if ((_rp.msg == "" || _rp.msg == "OK") && _rp.wResult != null) {
                TableDtlData = _rp.wResult;
                UcAgentCodeVM.wAgentCode = TableDtlData.wAgentCode;
                UcAgentCodeVM.GetAgentCommand.Execute(null);
            } else {
                TableDtlData = null;
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }
            IsBusy = false;
        }

        private async void SaveData() {
            //TableDtlData.wUpdBy = base.UpdateUserRid;
            TableDtlData.wUpdBy = LoginInfo.wUserRid ?? 0;
            string _rp = await __repository.SetTableTran(TableDtlData, PageActionType);
            if (_rp == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp);
            }
        }

        private async void DeleteData() {
            //TableDtlData.wUpdBy = base.UpdateUserRid;
            TableDtlData.wUpdBy = UpdateUserRid ?? 0;
            string _rp = await __repository.SetTableTran(TableDtlData, ActionType.DELETE);
            if (_rp == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp);
            }
        }

        #endregion private functions
    }
}