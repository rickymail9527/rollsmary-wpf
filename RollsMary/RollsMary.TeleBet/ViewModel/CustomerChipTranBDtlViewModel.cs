using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Model.Message;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.TeleBet.ViewModel {
    public class CustomerChipTranBDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CustomerChipTranBDtlViewModel>(TypeKey);
        }

        #region properties
        private ITelebetRepository _repository;
        #endregion

        #region Constructor
        public CustomerChipTranBDtlViewModel(ITelebetRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get {
                if (__ucAgentCdVM == null) {
                    __ucAgentCdVM = new UcAgentViewModel() { wIsEnabled = false };
                }
                return __ucAgentCdVM;
            }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }

        private UcCustomerIDViewModel __ucCustomerIDVM;
        public UcCustomerIDViewModel UcCustomerIDVM {
            get {
                if (__ucCustomerIDVM == null) {
                    __ucCustomerIDVM = new UcCustomerIDViewModel();
                    UcCustomerIDVM.PropertyChanged += UcCustomerIDVM_PropertyChanged;
                }
                return __ucCustomerIDVM;
            }
            set { Set(() => UcCustomerIDVM, ref __ucCustomerIDVM, value); }
        }

        private RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel _UcCompanyVM;
        public RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    _UcCompanyVM.IsShowAllLocation = UcCompanyVM.IsShowComp = _UcCompanyVM.IsShowCurrCode = _UcCompanyVM.IsShowAllCompany = _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.IsShowDropDownComp = true;
                }
                return _UcCompanyVM;
            }
        }

        private UcAmountViewModel __UcAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (__UcAmountVM == null) {
                    __UcAmountVM = new UcAmountViewModel() { wTxtAmount = Lang.wCashChip, IsTenk = true };
                }
                return __UcAmountVM;
            }
            set { Set(() => UcAmountVM, ref __UcAmountVM, value); }
        }

        private GetCustomerChipTranByRowID_TelebetResult _CustomerChipTranByRowID_TelebetResult;
        public GetCustomerChipTranByRowID_TelebetResult CustomerChipTranByRowID_Telebet {
            get { return _CustomerChipTranByRowID_TelebetResult; }
            set { Set(() => CustomerChipTranByRowID_Telebet, ref _CustomerChipTranByRowID_TelebetResult, value); }
        }

        private bool _IsDateEnabled = true;
        public bool IsDateEnabled {
            get { return _IsDateEnabled; }
            set { Set(() => IsDateEnabled, ref _IsDateEnabled, value); }
        }

        private bool _IsNNChipEnable;
        public bool IsNNChipEnable {
            get { return _IsNNChipEnable; }
            set { Set(() => IsNNChipEnable, ref _IsNNChipEnable, value); }
        }

        private Visibility _IsWithDrawVisiable;
        public Visibility IsWithDrawVisiable {
            get { return _IsWithDrawVisiable; }
            set { Set(() => IsWithDrawVisiable, ref _IsWithDrawVisiable, value); }
        }

        private Visibility _IsVisCardRowPage = Visibility.Collapsed;
        public Visibility IsVisCardRowPage {
            get { return _IsVisCardRowPage; }
            set { Set(() => IsVisCardRowPage, ref _IsVisCardRowPage, value); }
        }

        private bool _IsWithDrawEnable = true;
        public bool IsWithDrawEnable {
            get { return _IsWithDrawEnable; }
            set { Set(() => IsWithDrawEnable, ref _IsWithDrawEnable, value); }
        }
        private long? __authByUserRID;
        private long? __skipIVRAuthByUserRID;
        private bool IsCheckSuccess;
        #endregion

        #region Commmand
        private ICommand _Withdraw_ClickCommand;
        public ICommand Withdraw_ClickCommand {
            get {
                if (_Withdraw_ClickCommand == null) {
                    _Withdraw_ClickCommand = new RelayCommand(OnWithdraw_ClickCommand);
                }
                return _Withdraw_ClickCommand;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CUSTOMERCHIPTRANBDTL;
            ModuleTitle = "CustomerChipTranB Dtl";
            SetDtlTitleName(Lang.typeCUSTOMERCHIPTRANBDTL_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                if (ParamIn.bActionType == ActionType.INSERT) {
                    Set_CommandEnable(CommandLst.PrintCommand, false);
                }
            }
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            CustomerChipTranByRowID_Telebet.wCurrCode = UcAmountVM.wCurrCode;
            CustomerChipTranByRowID_Telebet.wCashChip = UcAmountVM.wAmount;

            if (UcCustomerIDVM.SelectedCustomerResult == null) {
                ShowMessage(DialogType.Information, Lang.txtMsgInfoAgentRequired);
                return false;
            }
            if (CustomerChipTranByRowID_Telebet.wCashChip == 0) {
                ShowMessage(DialogType.Information, Lang.global_msgErrCannotBeZero);
                return false;
            }
            if (CustomerChipTranByRowID_Telebet.wCurrCode != UcCustomerIDVM.wTelbCurrCode) {
                ShowMessage(DialogType.Information, Lang.msgDiffCustCurrCode);
                return false;
            }

            if (CustomerChipTranByRowID_Telebet.wCashChip < 0) {
                GetCustomerChipTranCurrAmtByCustRid_TelebetRp _c = _repository.GetCustomerChipTranCurrAmtByCustRid_Telebet(new GetCustomerChipTranCurrAmtByCustRid_TelebetRt { pCustomerRid = UcCustomerIDVM.SelectedCustomerResult.RowID });
                if (_c.wLst.Count() > 0) {
                    GetCustomerChipTranCurrAmtByCustRid_TelebetResult _data = _c.wLst.Where(w => w.wCompNo == LoginInfo.wCompNo && w.wCurrCode == CustomerChipTranByRowID_Telebet.wCurrCode).FirstOrDefault();
                    if (_data == null) {
                        ShowMessage(DialogType.Information, Lang.global_msgErrRtnGreaterOutstanding);
                        return false;
                    } else {
                        if (_data.wTotAmount - (-1 * CustomerChipTranByRowID_Telebet.wCashChip) < 0) {
                            ShowMessage(DialogType.Information, Lang.global_msgErrRtnGreaterOutstanding);
                            return false;
                        }
                    }
                }
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        //public override void Run_DelCommand() {
        //    SaveData('D');
        //    base.Run_DelCommand();
        //}
        #endregion

        #region private function
        private async void LoadData() {
            bool _isShowPrintCard = (Utils.CompControlDict.Keys.Contains("IS_SHOW_PRINT_CARD")
                                       && Utils.CompControlDict["IS_SHOW_PRINT_CARD"] == "Y");
            IsVisCardRowPage = _isShowPrintCard ? Visibility.Visible : Visibility.Collapsed;


            GetCustomerChipTranByRowID_TelebetRp _c = await _repository.GetCustomerChipTranByRowID_Telebet((ParamIn == null) ? -1 : ((EditChipTranMessage)ParamIn).RowId);
            CustomerChipTranByRowID_Telebet = _c.wData;
            if (CustomerChipTranByRowID_Telebet != null) {
                UcAgentCdVM.wAgentCodeIn = CustomerChipTranByRowID_Telebet.wAgentCodeIn;
                //UcAgentCdVM.wAgentCode = CustomerChipTranByRowID_Telebet.wAgentCode;
                UcAmountVM.wCurrCode = CustomerChipTranByRowID_Telebet.wCurrCode;
                UcAmountVM.wFxRate = CustomerChipTranByRowID_Telebet.wFxRate ?? 0;
                UcAmountVM.wAmount = (CustomerChipTranByRowID_Telebet.wFxRate ?? 0) * CustomerChipTranByRowID_Telebet.wCashChip;
                _UcCompanyVM.wCompNo = CustomerChipTranByRowID_Telebet.wCompNo;
                UcCustomerIDVM.wCustomerID = CustomerChipTranByRowID_Telebet.wCustomerRid ?? 0;
                //UcCustomerIDVM.wCustomerCode = CustomerChipTranByRowID_Telebet.wTelbCustomerID;
                if (CustomerChipTranByRowID_Telebet.wCompNo != LoginInfo.wCompNo) {
                    Set_CommandEnable(CommandLst.DelCommand, false);
                    Set_CommandEnable(CommandLst.SaveCommand, false);
                    ShowMessage(DialogType.Information, Lang.global_msgInfoCannotEditOtherCompanyData);
                }

                UcAmountVM.IsReadOnlywAmount = true;
                UcAmountVM.VisCurrCode = Visibility.Collapsed;
                UcCompanyVM.wIsEnabled = false;
                UcCustomerIDVM.IsReadOnlyCustomer = true;
                IsDateEnabled = false;
            } else {
                CustomerChipTranByRowID_Telebet = new GetCustomerChipTranByRowID_TelebetResult() {
                    RowID = 0,
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8),
                    wShift = LoginInfo.wInputShift,
                    wCounter = LoginInfo.wCounter,
                    wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                    wOrgDate = DateTime.UtcNow.AddHours(8),
                    wChipCode = "HKD",
                    wRefNo = "",
                    wCashChip = 0,
                    wNNChip = 0,
                    wTotSetAmt_Cash = 0,
                    wTotSetAmt_NN = 0,
                    wTranType = "CS",
                    wStoreType = "STORE_T",
                    wStatus = 'O',
                    wType = "TB",
                    wCurrCode = (LoginInfo.wCurrCodeAvailable.Contains("CNY")) ? "CNY" : LoginInfo.wCurrCode,
                    wFxRate = UcAmountVM.wFxRate,
                    wIsTransfer = 'N',
                    wIsInternal = "N",
                    wIsInterest = "N"
                };
                Set_CommandEnable(CommandLst.DelCommand, false);
            }

            if (CustomerChipTranByRowID_Telebet != null) {
                if (CustomerChipTranByRowID_Telebet.wType == "B") {
                    IsNNChipEnable = false;
                }
                if ((CustomerChipTranByRowID_Telebet.wCashChip + CustomerChipTranByRowID_Telebet.wNNChip) == (CustomerChipTranByRowID_Telebet.wTotSetAmt_Cash + CustomerChipTranByRowID_Telebet.wNNChip)) {
                    IsWithDrawEnable = false;
                }
                if (CustomerChipTranByRowID_Telebet.wType == "I") {
                    LoadReturn();
                }
            }
            //IsWithDrawVisiable = CustomerChipTranByRowID_Telebet.wType.Equals("TB") ? Visibility.Collapsed : Visibility.Visible;
            IsWithDrawVisiable = Visibility.Visible;

            IsWithDrawEnable = true;
        }

        private async void SaveData() {
            if (((EditChipTranMessage)ParamIn).bActionType == ActionType.INSERT) {
                if (CustomerChipTranByRowID_Telebet.wCashChip < 0) {
                    CustomerChipTranByRowID_Telebet.wCashChip = -1 * CustomerChipTranByRowID_Telebet.wCashChip;
                    CustomerChipTranByRowID_Telebet.wTranType = "CR";
                } else {
                    CustomerChipTranByRowID_Telebet.wTranType = "CS";
                }
                CustomerChipTranByRowID_Telebet.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
                //CustomerChipTranByRowID_Telebet.wTelbCustomerID = UcCustomerIDVM.wCustomerCode;
                //CustomerChipTranByRowID_Telebet.wAgentCName = UcAgentCdVM.wAgentCName;
                //CustomerChipTranByRowID_Telebet.wAgentEName = UcAgentCdVM.AgentData == null ? string.Empty : UcAgentCdVM.AgentData.wEName;
                CustomerChipTranByRowID_Telebet.wShift = LoginInfo.wInputShift;
                CustomerChipTranByRowID_Telebet.wCounter = LoginInfo.wCounter;
                CustomerChipTranByRowID_Telebet.wIsInterest = "N";
                CustomerChipTranByRowID_Telebet.wIsInternal = "N";
                CustomerChipTranByRowID_Telebet.wUpdBy = base.UpdateUserRid ?? 0;
                CustomerChipTranByRowID_Telebet.wUpdDt = DateTime.UtcNow.AddHours(8);
                CustomerChipTranByRowID_Telebet.wAuthBy = base.UpdateAuthRid ?? 0;
                //CustomerChipTranByRowID_Telebet.wCurrCName = UcAmountVM.CurrCodeResult.Where(p => p.wCurrCode == UcAmountVM.wCurrCode).FirstOrDefault().wCName;
                CustomerChipTranByRowID_Telebet.wCustomerRid = UcCustomerIDVM.wCustomerID;
            } else {
                CustomerChipTranByRowID_Telebet.wUpdBy = base.UpdateUserRid ?? 0;
                CustomerChipTranByRowID_Telebet.wAuthBy = base.UpdateAuthRid ?? 0;
                CustomerChipTranByRowID_Telebet.wUpdDt = DateTime.UtcNow.AddHours(8);
            }

            List<GetCustomerChipTranByRowID_TelebetResult> CustomerChipTranList = new List<GetCustomerChipTranByRowID_TelebetResult>();
            CustomerChipTranList.Add(CustomerChipTranByRowID_Telebet);
            SetBaseRp _rtn = await _repository.SetCustomerChipTran(new SetCustomerChipTranRt() {
                bActionType = (((EditChipTranMessage)ParamIn).bActionType == ActionType.INSERT) ? 'I' : 'U',
                pCustomerChipTranData = CustomerChipTranList.ToArray()
            });


            if (_rtn.msg == "OK") {
                SendCustomerChipTranSMS(_rtn.ReturnRowID);
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }

            /*
			TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
			TransferModel pTM = new TransferModel();
			pTM.wCustomerRid = CustomerChipTranByRowID_Telebet.wCustomerRid;
			//pTM.wDepositor = CustomerChipTranByRowID_Telebet.wDepositor;
			pTM.wFuncCd = FunctionCd;
			pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
			int _tmpDtlCount = 1;

			//Create
			#region "Create"
			if (((EditChipTranMessage)ParamIn).bActionType == ActionType.INSERT) {
				//Gen FROM Record      
				pTM.TransferDtl.Add(new TransferModelDtl() {
					TranID = 1,
					DtlID = _tmpDtlCount,
					wTranSeq = _tmpDtlCount,
					wTransferTranType = TransferTranType.FROM,
					wTransferType = TransferType.CUSTCHIP,
					RowID = CustomerChipTranByRowID_Telebet.RowID,
					wAgentCodeIn = CustomerChipTranByRowID_Telebet.wAgentCodeIn,
					wType = CustomerChipTranByRowID_Telebet.wType,
					wCompNo = CustomerChipTranByRowID_Telebet.wCompNo,
					wAmount = UcAmountVM.wAmount,
					wCurrCode = UcAmountVM.wCurrCode,
					wFxRate = UcAmountVM.wFxRate,
					wRefNo = CustomerChipTranByRowID_Telebet.wRefNo,
					wRemark = CustomerChipTranByRowID_Telebet.wRemark,



					//CustomerChipDtl = new CustomerChipTranDtl() {
					//	DtlID = _tmpDtlCount,
					//	wStoreType = CustomerChipTranByRowID_Telebet.wStoreType,
					//	wIOURefNo = CustomerChipTranByRowID_Telebet.wIOURefNo,
					//	wPrtPage = CustomerChipTranByRowID_Telebet.wPrtPage ?? 0,
					//	wPrtRow = CustomerChipTranByRowID_Telebet.wPrtRow ?? 0,
					//	wTelbCustomerID = CustomerChipTranByRowID_Telebet.wTelbCustomerID,
					//	wCashChip_ToNew = CustomerChipTranByRowID_Telebet.wCashChip_ToNew ?? 0
					//}
				});
				_tmpDtlCount++;
			}
			#endregion
			#region "Update"
			else {
				pTM.TransferDtl.Add(new TransferModelDtl() {
					TranID = 1,
					DtlID = _tmpDtlCount,
					wTranSeq = _tmpDtlCount,
					wTransferTranType = TransferTranType.UPDATE,
					wTransferType = TransferType.CUSTCHIP,
					RowID = CustomerChipTranByRowID_Telebet.RowID,
					wAgentCodeIn = CustomerChipTranByRowID_Telebet.wAgentCodeIn,
					wType = CustomerChipTranByRowID_Telebet.wType,
					wCompNo = CustomerChipTranByRowID_Telebet.wCompNo,
					wAmount = UcAmountVM.wAmount,
					wPenalty = 0,
					wCurrCode = UcAmountVM.wCurrCode,
					wFxRate = UcAmountVM.wFxRate,
					wRefNo = CustomerChipTranByRowID_Telebet.wRefNo,
					wRemark = CustomerChipTranByRowID_Telebet.wRemark,

					//CustomerChipDtl = new CustomerChipTranDtl() {
					//	DtlID = _tmpDtlCount,
					//	wStoreType = CustomerChipTranByRowID_Telebet.wStoreType,
					//	wIOURefNo = CustomerChipTranByRowID_Telebet.wIOURefNo,
					//	wPrtPage = CustomerChipTranByRowID_Telebet.wPrtPage ?? 0,
					//	wPrtRow = CustomerChipTranByRowID_Telebet.wPrtRow ?? 0,
					//	wTelbCustomerID = CustomerChipTranByRowID_Telebet.wTelbCustomerID,
					//	wCashChip_ToNew = CustomerChipTranByRowID_Telebet.wCashChip_ToNew ?? 0
					//}
				});
			}
			#endregion "Update"
			pTCM.pTM = pTM;
			bool _RtnResult = Set_Transfer(ref pTCM, true);
			if (_RtnResult) {
				base.Run_CloseCommand();
				ShowMessage(DialogType.Information, Lang.global_msgSuccess);
			}
			*/
        }

        private async void LoadReturn() {
            GetCustomerChipTranReturnRt _rt = new GetCustomerChipTranReturnRt() { };
            _rt.pRefNo = CustomerChipTranByRowID_Telebet.wRefNo;

            GetCustomerChipTranReturnRp _c = await _repository.GetCustomerChipTranReturn(_rt);
            if (_c.msg == "OK") {
                if (_c.wRecordCount > 0) {
                    Set_CommandEnable(CommandLst.SaveCommand, false);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
            }
        }

        private void OnWithdraw_ClickCommand() {
            Check_ActionCodeProcess("EDIT", new EditChipTranMessage() { bData = CustomerChipTranByRowID_Telebet, pTableName = "vwCustomerChipTranB", pActionType = 'I', bActionType = ActionType.EDIT });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "UPDATE") {
                if (base.UpdateAuthRid != null) {
                    __authByUserRID = CustomerChipTranByRowID_Telebet.wAuthBy = base.UpdateAuthRid;
                    __skipIVRAuthByUserRID = base.UpdateAuthRid;
                }
                if (__authByUserRID == base.UpdateUserRid || __skipIVRAuthByUserRID == base.UpdateUserRid) {
                    ShowMessage(DialogType.Error, Lang.global_msgErrUpdByEqualAuthBy);
                    __authByUserRID = null;
                    __skipIVRAuthByUserRID = null;
                    IsCheckSuccess = false;
                } else {
                    IsCheckSuccess = true;
                    Run_SaveCommand();
                }
            } else {
                // Core View
                CreatePageChipTranWithDraw(pParam);
            }
        }

        private void CreatePageChipTranWithDraw(ModelBase pParam) {
            //舊版本暫時沒做這個模塊的處理

            //if (CustomerChipTranByRowIDResult != null) {
            //    if (CustomerChipTranByRowID_Telebet.wCompNo != LoginInfo.wCompNo || (CustomerChipTranByRowID_Telebet.wCurrCode != LoginInfo.wCurrCode && LoginInfo.wIsMultCurrCode != "Y")) {
            //        ShowMessage(DialogType.Information, Lang.global_msgInfoCannotEditOtherCompanyData);
            //        return;
            //    }
            //}
            //CreatePopup(typeof(ChipTranWithdrawView), "", new EditChipTranMessage() {
            //    pTableName = "vwCustomerChipTranB",
            //    bData = pParam.bData,
            //    bFunctionCd = ViewModelCode.CHIPTRANWITHDRAW,
            //}, true, ActionType.EDIT);

        }

        private void SendCustomerChipTranSMS(long pCustomerChipTranRid) {
            if (SysInfo.GetLoginInfoSysParam("ON_TELB", "") == "Y") { //2019-07-17 新SCM系統才發
                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                _smsModel.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
                _smsModel.MainCompNo = LoginInfo.wCompNo;
                _smsModel.ActionType = 'I';
                _smsModel.RowID = pCustomerChipTranRid;
                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") == "Y") {
                    _smsModel.SMSType = SMSTemplateType.SMS_SCMV3_CUSTSTORE;
                } else {
                    _smsModel.SMSType = SMSTemplateType.SMS_CUSTSTORE;
                }

                smsModelList.Add(_smsModel);
                BaseSetSMS(smsModelList);
            }
        }

        private void UcCustomerIDVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wCustomerCName")
                UcAgentCdVM.wAgentCodeIn = UcCustomerIDVM.wAgentCodeIn;
        }
        #endregion
    }
}
