using System.Collections.Generic;
using System.Windows;
using System.Windows.Input;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Rolling.RollingService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Pit;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Rolling.ViewModel.Popup {
    public class PopupRollingRequestEditViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRollingRequestEditViewModel>(TypeKey);
        }

        /// <summary>
        /// Initializes a new instance of the PopupRollingConfirmViewMode class.
        /// </summary>
        public PopupRollingRequestEditViewModel() {
            FunctionCd = ViewModelCode.PITREQUESTEDIT;
            TitleName = "";// Lang.txtNewBankAccount;
            //    TitleName = Lang.txtNewBankAccount;
        }

        public override void Preload() {

            if (ParamIn.bData is GetPitRequestListResult) {
                GetPitRequestItem = (GetPitRequestListResult)Share.Utils.CloneObject((ParamIn.bData));
                UcAgentCdVM.wAgentCodeIn = GetPitRequestItem.ToAgentCodeIn;
                //   GetPitRequestItem.ShowType
                //TranType == "CHECKIN" || q.TranType == "ADDCAPITAL"
                //TranTypeOptLst = Share.Global.OptionLst.Pit.RequestTranTypeLst.CageOptions;
                // TranTypeOptLst = Share.Global.OptionLst.Pit.RequestTranTypeLst.CheckInOptions;
            }
            FlowType = ParamIn.bFlowCd;
            if (ParamIn.bFlowCd == "CHECKIN") {
                //    RequestTranTypeLst RequestTranLst = new RequestTranTypeLst();
                TranTypeOptLst = RequestTranTypeLst.CheckInOptions;
            }

            if (ParamIn.bFlowCd == "CAGE") {
                TranTypeOptLst = RequestTranTypeLst.CageOptions;
            }


            base.Preload();
        }

        private string _flowType;
        public string FlowType {
            get { return _flowType; }
            set {
                Set(() => FlowType, ref _flowType, value);


            }
        }


        private string _actionType;

        private GetPitRequestListResult _GetPitRequestItem = new GetPitRequestListResult();
        public GetPitRequestListResult GetPitRequestItem {
            get { return _GetPitRequestItem; }
            set {
                Set(() => GetPitRequestItem, ref _GetPitRequestItem, value);


            }
        }

        private List<Option> _TranTypeOptLst = new List<Option>();
        public List<Option> TranTypeOptLst {
            get { return _TranTypeOptLst; }
            set {
                Set(() => TranTypeOptLst, ref _TranTypeOptLst, value);
            }
        }

        private string _bankCode = "";
        public string BankCode {
            get {
                return _bankCode;
            }
            set {
                Set(() => BankCode, ref _bankCode, value);
            }
        }

        private string _branchName = "";
        public string BranchName {
            get {
                return _branchName;
            }
            set {
                Set(() => BranchName, ref _branchName, value);
            }
        }

        private string _bankAccName = "";
        public string BankAccName {
            get {
                return _bankAccName;
            }
            set {
                Set(() => BankAccName, ref _bankAccName, value);
            }
        }


        private string _bankAccNum = "";
        public string BankAccNum {
            get {
                return _bankAccNum;
            }
            set {
                Set(() => BankAccNum, ref _bankAccNum, value);
            }
        }



        #region ICommand





        private ICommand _CancelCommand;
        public ICommand CancelCommand {
            get {
                if (_CancelCommand == null) {

                    _CancelCommand = new RelayCommand<object>((param) => Cancel());
                }
                return _CancelCommand;
            }
        }

        public void Cancel() {



            base.Run_CloseCommand(PopupResultType.Success);
        }

        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get {
                if (__ucAgentCdVM == null) {
                    __ucAgentCdVM = new UcAgentViewModel(this.FunctionCd);
                    __ucAgentCdVM.IsShowAgentRemark = false;
                    __ucAgentCdVM.isVisCName = Visibility.Hidden;
                    __ucAgentCdVM.isVisNickName = Visibility.Hidden;
                    __ucAgentCdVM.wAgentCodeText = Lang.txtTransferAgentCodeIn;

                    __ucAgentCdVM.PropertyChanged -= __ucAgentCdVM_PropertyChanged;

                    __ucAgentCdVM.PropertyChanged += __ucAgentCdVM_PropertyChanged;

                }
                return __ucAgentCdVM;
            }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }



        private ICommand _SubmitCommand;
        public ICommand SubmitCommand {
            get {
                if (_SubmitCommand == null) {

                    _SubmitCommand = new RelayCommand<object>((param) => Submit());
                }
                return _SubmitCommand;
            }
        }
        /*    public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
                if (pFunctionCd == ViewModelCode.POPUPADDNEWBANKACCOUNTCONFIRM && pRtnType == PopupResultType.Success) {
                    BankInfoDataModel.OrgBankAccNum = BankInfoDataModel.BankAccNum;
                    ParamOut = new ModelBase() { bData = BankInfoDataModel, bFunctionCd = ViewModelCode.POPUPADDNEWBANKACCOUNTCONFIRM, bActionType = ParamIn.bActionType };
                    base.Run_CloseCommand(PopupResultType.Success);

                }
                base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            }
            */


        private void __ucAgentCdVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    GetPitRequestItem.ToAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
                    break;
            }
        }




        public void Submit() {


            ParamOut = new ModelBase() { bData = GetPitRequestItem, bActionType = ParamIn.bActionType, bFunctionCd = ViewModelCode.PITREQUESTEDIT, bRowID = ParamIn.bRowID, bFlowCd = ParamIn.bFlowCd };
            base.Run_CloseCommand(PopupResultType.Success);
            //   BankInfoDataModel.OrgBankAccNum = BankInfoDataModel.BankAccNum;
            //   ParamOut = new ModelBase() { bData = BankInfoDataModel, bFunctionCd = ViewModelCode.POPUPADDNEWBANKACCOUNTCONFIRM, bActionType = ParamIn.bActionType };




            /*
                        BankInfoDataModel.OrgBankAccNum = BankInfoDataModel.BankAccNum;
                        ParamOut = new ModelBase() { bData = BankInfoDataModel, bFunctionCd = ViewModelCode.POPUPADDNEWBANKACCOUNT, bActionType = ParamIn.bActionType };

            */

            /*

            if (string.IsNullOrEmpty(BankInfoDataModel.BankCode)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.wBank + ")");
                return;
            }


            if (string.IsNullOrEmpty(BankInfoDataModel.BranchName)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.wBranchName + ")");
                return;
            }
            if (string.IsNullOrEmpty(BankInfoDataModel.BankAccNum)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.wBankNumber + ")");
                return;
            }

            if (string.IsNullOrEmpty(BankInfoDataModel.BankAccName)) {
                ShowMessage(DialogType.Error, Lang.msgInfoInputMissing + " (" + Lang.wBankAccName + ")");
                return;
            }*/


            // CreatePopup(typeof(PopupAddNewBankConfirmView), ViewModelCode.POPUPADDNEWBANKACCOUNTCONFIRM, BankInfoDataModel, false, ActionType.INSERT, true);

            /*if (!ShowDialogMessage("新增銀行戶口\n\n銀行名稱:"+BankInfoDataModel.BankCode+"\n銀行分行名稱:"+BankInfoDataModel.BranchName+" \n銀行戶口號碼: "+BankInfoDataModel.OrgBankAccNum+"\n銀行戶口名稱: "+BankInfoDataModel.BankAccName, DialogType.Confirm)) {
                    return;
            }
          
         */
        }
        #endregion RelayCommand
    }
}
