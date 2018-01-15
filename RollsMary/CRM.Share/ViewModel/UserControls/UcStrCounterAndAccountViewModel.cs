using CRM.Share.Global;
using CRM.Share.Helper;
using CRM.Share.Model;
using CRM.Share.Service;
using CRM.Share.ShareService;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Share.ViewModel.UserControls {

    public class UcStrCounterAndAccountViewModel : ViewModelBase, INotifyPropertyChanged {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcAgentVM != null) {
                __UcAgentVM.PropertyChanged -= UcAgentVM_PropertyChanged;
                __UcAgentVM.Cleanup();
            }
            if (__UcAgentVM1 != null) {
                __UcAgentVM1.PropertyChanged -= UcAgentVM1_PropertyChanged;
                __UcAgentVM1.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcStrCounterAndAccountViewModel>(TypeKey);
            /**************************************************************/
        }

        private IShareRepository __repository;
        private bool _isVisible;

        private UcStrCounterAndAccountModel _oldStrValues = new UcStrCounterAndAccountModel();

        //Constructor
        //public UcStrCounterAndAccountViewModel(bool isDebitAgentEnabled = false) {
        //    __repository = new ShareRepository();
        //    LoadData();
        //    IsEnable = true;
        //    IsDebitAgentEnabled = isDebitAgentEnabled;
        //    IsVisibleDebitAccount = Visibility.Visible;
        //}

        ////Constructor
        //public UcStrCounterAndAccountViewModel(Visibility isVisibleDebitAccount, bool isDebitAgentEnabled = false) {
        //    __repository = new ShareRepository();
        //    LoadData();
        //    IsEnable = true;
        //    IsDebitAgentEnabled = isDebitAgentEnabled;
        //    IsVisibleDebitAccount = isVisibleDebitAccount;
        //}

        //public UcStrCounterAndAccountViewModel(bool isUpdate, bool isDebitAgentEnabled = false) {
        //    __repository = new ShareRepository();

        //    IsUpdate = isUpdate;
        //    LoadData(isUpdate);
        //    IsEnable = true;
        //    IsDebitAgentEnabled = isDebitAgentEnabled;
        //    IsVisibleDebitAccount = Visibility.Visible;
        //}

        public UcStrCounterAndAccountViewModel(Visibility isVisibleDebitAccount, bool isUpdate, bool isDebitAgentEnabled) {
            __repository = new ShareRepository();

            IsUpdate = isUpdate;
            LoadData(isUpdate);
            IsEnable = true;
            IsDebitAgentEnabled = isDebitAgentEnabled;
            IsVisibleDebitAccount = isVisibleDebitAccount;
        }

        public bool IsVisible {
            get {
                return _isVisible;
            }
            set {
                Set(() => IsVisible, ref _isVisible, value);
            }
        }

        private Option __selectedDepartment;

        public Option SelectedDepartment {
            get {
                return __selectedDepartment;
            }
            set {
                Set(() => SelectedDepartment, ref __selectedDepartment, value);
                wDepartmentRequested = value != null ? value.Key : string.Empty;
            }
        }

        private Option __followUpDeptCd;

        public Option FollowUpDeptCd {
            get { return __followUpDeptCd; }
            set {
                Set(() => FollowUpDeptCd, ref __followUpDeptCd, value);
                wDeptFollwedCd = value == null ? string.Empty : value.Key;
            }
        }

        private Option __selectedDebitStrCounter;

        public Option SelectedDebitStrCounter {
            get {
                return __selectedDebitStrCounter;
            }
            set {
                Set(() => SelectedDebitStrCounter, ref __selectedDebitStrCounter, value);
                wDebitStrCounter = value != null ? value.Key : string.Empty;
            }
        }

        private Option __selectedRequestedStrCounter;

        public Option SelectedRequestedStrCounter {
            get {
                return __selectedRequestedStrCounter;
            }
            set {
                Set(() => SelectedRequestedStrCounter, ref __selectedRequestedStrCounter, value);
                wReqStrCounter = value != null ? value.Key : string.Empty;
            }
        }

        private Option __selectedEventCode;

        public Option SelectedEventCode {
            get {
                return __selectedEventCode;
            }
            set {
                Set(() => SelectedEventCode, ref __selectedEventCode, value);
                if (value != null) {
                    wEventCodeRid = long.Parse(value.Key);
                }
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCCOMPANY;
            ModuleTitle = "Uc Service Counter And Account";
            base.Set_ViewModel();
        }

        private string __comboText;

        public string ComboText {
            get {
                return __comboText;
            }
            set {
                Set(() => ComboText, ref __comboText, value);
                IsDirty = true;
                if (__tmpassistantBookerLst != null) {
                    if (!string.IsNullOrEmpty(value))
                        AssistantBookerLst = new ObservableCollection<GetAgentAuthListsResult>(__tmpassistantBookerLst.Where(obj => obj.wCName.ToLower().IndexOf(value.ToLower()) >= 0).ToList());
                    else
                        AssistantBookerLst = new ObservableCollection<GetAgentAuthListsResult>(__tmpassistantBookerLst);
                }
                RaisePropertyChanged("ComboText");
            }
        }

        private string __cmbClientText;

        public string cmbClientText {
            get {
                return __cmbClientText;
            }
            set {
                Set(() => cmbClientText, ref __cmbClientText, value);
                if (__tmpClientRequestLst != null) {
                    if (!string.IsNullOrEmpty(value))
                        ClientRequestLst = new ObservableCollection<GetAgentAuthListsResult>(__tmpClientRequestLst.Where(obj => obj.wCName.ToLower().IndexOf(value.ToLower()) >= 0).ToList());
                    else
                        ClientRequestLst = new ObservableCollection<GetAgentAuthListsResult>(__tmpClientRequestLst.ToList());
                }
            }
        }

        private string __cmbDebitClientText;

        public string cmbDebitClientText {
            get {
                return __cmbDebitClientText;
            }
            set {
                Set(() => cmbDebitClientText, ref __cmbDebitClientText, value);
                if (__tmpDebitClientReqLst != null) {
                    if (!string.IsNullOrEmpty(value))
                        DebitClientReqLst = new ObservableCollection<GetAgentAuthListsResult>(__tmpDebitClientReqLst.Where(obj => obj.wCName.ToLower().IndexOf(value.ToLower()) >= 0).ToList());
                    else
                        DebitClientReqLst = new ObservableCollection<GetAgentAuthListsResult>(__tmpDebitClientReqLst.ToList());
                }
            }
        }

        private string __cmbOwnerText;

        public string cmbOwnerText {
            get {
                return __cmbOwnerText;
            }
            set {
                Set(() => cmbOwnerText, ref __cmbOwnerText, value);
                //ComboBox不需要過濾授權人
                //if (__tmpOwnerLst != null) {
                //    if (!string.IsNullOrEmpty(value))
                //        OwnerLst = new ObservableCollection<GetAgentAuthList_ByAgentCodeInResult>(__tmpOwnerLst.Where(obj => obj.wCName.ToLower().IndexOf(value.ToLower()) >= 0).ToList());
                //    else
                //        OwnerLst = new ObservableCollection<GetAgentAuthList_ByAgentCodeInResult>(__tmpOwnerLst);
                //}
                //RaisePropertyChanged("cmbOwnerText");
            }
        }

        private string __cmbStaffReqText;

        public string cmbStaffReqText {
            get {
                return __cmbStaffReqText;
            }
            set {
                if (__cmbStaffReqText == value)
                    return;

                Set(() => cmbStaffReqText, ref __cmbStaffReqText, value);
                if (__tmpStaffReqLst != null) {
                    if (!string.IsNullOrEmpty(value))
                        StaffReqLst = __tmpStaffReqLst.Where(obj => obj.wCName.ToLower().Contains(value.ToLower())).ToList();
                    else
                        StaffReqLst = __tmpStaffReqLst.ToList();
                }

                if (!IsInitState) {
                    ComboText = value;
                }

                RaisePropertyChanged("ShowRequestStaffDropDown");
            }
        }
        private string __staffReqName;

        public string StaffReqName {
            get {
                return __staffReqName;
            }
            set {
                Set(() => StaffReqName, ref __staffReqName, value);
            }
        }
        private string __staffFollName;

        public string StaffFollName {
            get {
                return __staffFollName;
            }
            set {
                Set(() => StaffFollName, ref __staffFollName, value);
            }
        }
        private string __departmentName;

        public string DepartmentName {
            get {
                return __departmentName;
            }
            set {
                Set(() => DepartmentName, ref __departmentName, value);
            }
        }
        private string __followUpDeptName;

        public string FollowUpDeptName {
            get {
                return __followUpDeptName;
            }
            set {
                Set(() => FollowUpDeptName, ref __followUpDeptName, value);
            }
        }
        private string __debitStrCounterName;

        public string DebitStrCounterName {
            get {
                return __debitStrCounterName;
            }
            set {
                Set(() => DebitStrCounterName, ref __debitStrCounterName, value);
            }
        }
        private string __requestedStrCounterName;

        public string RequestedStrCounterName {
            get {
                return __requestedStrCounterName;
            }
            set {
                Set(() => RequestedStrCounterName, ref __requestedStrCounterName, value);
            }
        }

        //private bool __isFocusingRequestStaff = false;
        //public bool IsFocusingRequestStaff {
        //    get { return __isFocusingRequestStaff; }
        //    set { Set(() => IsFocusingRequestStaff, ref __isFocusingRequestStaff, value); StaffReqLst = __tmpStaffReqLst.ToList(); RaisePropertyChanged("ShowRequestStaffDropDown"); }
        //}

        //public bool ShowRequestStaffDropDown {
        //    get { return IsFocusingRequestStaff && !String.IsNullOrEmpty(cmbStaffReqText); }
        //}

        private bool __isEnableDepositAmt = true;

        public bool IsEnableDepositAmt {
            get {
                return __isEnableDepositAmt;
            }
            set {
                Set(() => IsEnableDepositAmt, ref __isEnableDepositAmt, value);
            }
        }

        private bool __isShowDepositAmt = true;

        public bool IsShowDepositAmt {
            get {
                return __isShowDepositAmt;
            }
            set {
                Set(() => IsShowDepositAmt, ref __isShowDepositAmt, value);
            }
        }

        private bool __isVisibleDebitSerCounter = true;

        public bool IsVisibleDebitSerCounter {
            get {
                return __isVisibleDebitSerCounter;
            }
            set {
                Set(() => IsVisibleDebitSerCounter, ref __isVisibleDebitSerCounter, value);
            }
        }

        private decimal __wDepositAmt;

        public decimal wDepositAmt {
            get {
                return __wDepositAmt;
            }
            set {
                Set(() => wDepositAmt, ref __wDepositAmt, value);
            }
        }

        private DateTime? __wDepositDebitDate = DateTime.Now;
        public DateTime? wDepositDebitDate {
            get { return __wDepositDebitDate; }
            set { Set(() => wDepositDebitDate, ref __wDepositDebitDate, value); }
        }

        private string __staffFollwedText;

        public string StaffFollwedText {
            get {
                return __staffFollwedText;
            }
            set {
                Set(() => StaffFollwedText, ref __staffFollwedText, value);
                if (!IsInitState) {
                    if (__staffFollwedText != null && (PageActionType == ActionType.INSERT || PageActionType == ActionType.EDIT) && StaffFollLst != null) {
                        if (StaffFollLst.Where(obj => obj.wCName.ToString() == __staffFollwedText.ToString()).FirstOrDefault() != null) {
                            wStaffTelephone = StaffFollLst.Where(obj => obj.wCName.ToString() == __staffFollwedText.ToString()).FirstOrDefault().wPrivateTel;
                        }
                    }
                }
            }
        }

        private string __eventCodeText;

        public string EventCodeText {
            get {
                return __eventCodeText;
            }
            set {
                Set(() => EventCodeText, ref __eventCodeText, value);
            }
        }

        private Provider.StaffSuggestionProvider __staffReqLstProvide;
        public Provider.StaffSuggestionProvider StaffReqLstProvide {
            get { return this.__staffReqLstProvide; }
            set {
                Set(() => StaffReqLstProvide, ref __staffReqLstProvide, value);
            }
        }
        private Option __selectedStaffReq;
        public Option SelectedStaffReq {
            get { return this.__selectedStaffReq; }
            set {
                Set(() => SelectedStaffReq, ref __selectedStaffReq, value);
                if (__selectedStaffReq != null) {
                    wStaffRequestedName = __selectedStaffReq.Key;
                    wStaffRequested = __selectedStaffReq.KeyID.ToString();
                    if (!string.IsNullOrEmpty(wStaffRequested) && __tmpStaffReqLst != null && !IsEditMode) {
                        if (__tmpStaffReqLst.FirstOrDefault(obj => obj.RowID == __selectedStaffReq.KeyID) != null) {
                            wAssistantBooker = __tmpStaffReqLst.FirstOrDefault(obj => obj.RowID == __selectedStaffReq.KeyID).wCName;
                            string _assistantBookerPhn = __tmpStaffReqLst.FirstOrDefault(obj => obj.RowID == __selectedStaffReq.KeyID).wPrivateTel;
                            if (!string.IsNullOrWhiteSpace(_assistantBookerPhn)) {
                                wAssistantBookerPhn = _assistantBookerPhn;
                            } else {
                                wAssistantBookerPhn = string.Empty;
                            }
                            ComboText = wAssistantBooker;
                        }
                    }
                    IsEditMode = false;
                } else {
                    wAssistantBooker = string.Empty;
                    wAssistantBookerPhn = string.Empty;
                    ComboText = string.Empty;
                }
                wStaffRequestedName = value != null ? value.Key : string.Empty;
                cmbStaffReqText = value != null ? value.Key : string.Empty;
                wStaffRequested = value != null ? value.KeyID.ToString() : "0";
            }
        }

        private Provider.StaffSuggestionProvider __staffFollstProvide;
        public Provider.StaffSuggestionProvider StaffFollProvide {
            get { return this.__staffFollstProvide; }
            set {
                Set(() => StaffFollProvide, ref __staffFollstProvide, value);
            }
        }
        private Option __selectStaffFoll;
        public Option SelectStaffFoll {
            get { return this.__selectStaffFoll; }
            set {
                Set(() => SelectStaffFoll, ref __selectStaffFoll, value);
                wStaffFollwedRid = value != null ? Convert.ToInt64(value.KeyID) : 0;
                StaffFollwedText = value != null ? value.Key : string.Empty;
            }
        }
        #region input commands

        private ICommand __searchDebitAccountCommand;

        public ICommand SearchDebitAccountCommand {
            get {
                if (__searchDebitAccountCommand == null) {
                    __searchDebitAccountCommand = new RelayCommand(() => SearchDebitAccountInfo());
                }
                return __searchDebitAccountCommand;
            }
        }

        private ICommand __searchAssistantBrokerCommand;

        public ICommand SearchAssistantBrokerCommand {
            get {
                if (__searchAssistantBrokerCommand == null) {
                    __searchAssistantBrokerCommand = new RelayCommand(() => SearchAssistantBrokerInfo());
                }
                return __searchAssistantBrokerCommand;
            }
        }

        private ICommand __SearchDebitClientAccountCommand;

        public ICommand SearchDebitClientAccountCommand {
            get {
                if (__SearchDebitClientAccountCommand == null) {
                    __SearchDebitClientAccountCommand = new RelayCommand(() => SearchDebitClientAccountInfo());
                }
                return __SearchDebitClientAccountCommand;
            }
        }

        private ICommand __SearchStaffRequestedCommand;

        public ICommand SearchStaffRequestedCommand {
            get {
                if (__SearchStaffRequestedCommand == null) {
                    __SearchStaffRequestedCommand = new RelayCommand(() => SearchStaffRequestedInfo());
                }
                return __SearchStaffRequestedCommand;
            }
        }

        private ICommand __SwitchDepositAmtCommand;

        public ICommand SwitchDepositAmtCommand {
            get {
                if (__SwitchDepositAmtCommand == null) {
                    __SwitchDepositAmtCommand = new RelayCommand(() => SwitchDepositAmt());
                }
                return __SwitchDepositAmtCommand;
            }
        }

        #endregion input commands

        #region "getters and setters"

        private UcAgentViewModel __UcAgentVM;

        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __UcAgentVM.wAgentCodeText = Lang.wActReqForBooking;
                    __UcAgentVM.wAgentCodeMinWidth = 160;
                    __UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                    __UcAgentVM.IsShowAgentRemark = false;
                    //__UcAgentVM.IsUseAsync = true;
                }
                return __UcAgentVM;
            }
        }

        private UcAgentViewModel __UcAgentVM1;

        public UcAgentViewModel UcAgentVM1 {
            get {
                if (__UcAgentVM1 == null) {
                    __UcAgentVM1 = new UcAgentViewModel(this.FunctionCd);
                    __UcAgentVM1.wAgentCodeText = Lang.wDebitAccount;
                    __UcAgentVM1.wAgentCodeMinWidth = 160;
                    __UcAgentVM1.PropertyChanged += UcAgentVM1_PropertyChanged;
                    __UcAgentVM1.IsShowAgentRemark = false;
                    //__UcAgentVM.IsUseAsync = true;
                }
                return __UcAgentVM1;
            }
        }

        private ObservableCollection<Option> __serviceCountLst;

        public ObservableCollection<Option> ServiceCountLst {
            get { return this.__serviceCountLst; }
            set {
                Set(() => ServiceCountLst, ref __serviceCountLst, value);
            }
        }

        private ObservableCollection<Option> __debitAccountLst;

        public ObservableCollection<Option> DebitAccountLst {
            get { return this.__debitAccountLst; }
            set {
                Set(() => DebitAccountLst, ref __debitAccountLst, value);
            }
        }

        private ObservableCollection<Option> __agentLst;

        public ObservableCollection<Option> AgentLst {
            get { return this.__agentLst; }
            set {
                Set(() => AgentLst, ref __agentLst, value);
            }
        }

        private List<GetAgentAuthListsResult> __tmpassistantBookerLst;
        private ObservableCollection<GetAgentAuthListsResult> __assistantBookerLst;

        public ObservableCollection<GetAgentAuthListsResult> AssistantBookerLst {
            get { return this.__assistantBookerLst; }
            set {
                Set(() => AssistantBookerLst, ref __assistantBookerLst, value);
            }
        }

        private List<GetAgentAuthListsResult> __tmpClientRequestLst;
        private ObservableCollection<GetAgentAuthListsResult> __clientRequestLst;

        public ObservableCollection<GetAgentAuthListsResult> ClientRequestLst {
            get { return this.__clientRequestLst; }
            set {
                Set(() => ClientRequestLst, ref __clientRequestLst, value);
            }
        }

        private List<GetAgentAuthListsResult> __tmpDebitClientReqLst;
        private ObservableCollection<GetAgentAuthListsResult> __debitClientReqLst;

        public ObservableCollection<GetAgentAuthListsResult> DebitClientReqLst {
            get { return this.__debitClientReqLst; }
            set {
                Set(() => DebitClientReqLst, ref __debitClientReqLst, value);
            }
        }

        private List<GetAgentAuthList_ByAgentCodeInResult> __tmpOwnerLst;
        private ObservableCollection<GetAgentAuthList_ByAgentCodeInResult> __ownerLst;

        public ObservableCollection<GetAgentAuthList_ByAgentCodeInResult> OwnerLst {
            get { return this.__ownerLst; }
            set {
                Set(() => OwnerLst, ref __ownerLst, value);
            }
        }

        private List<GetUsers_ByDeptResult> __AllStaffReqLst;
        private List<GetUsers_ByDeptResult> __tmpStaffReqLst;
        private List<GetUsers_ByDeptResult> __staffReqLst;

        public List<GetUsers_ByDeptResult> StaffReqLst {
            get { return this.__staffReqLst; }
            set {
                Set(() => StaffReqLst, ref __staffReqLst, value);
                this.StaffReqLstProvide = new Provider.StaffSuggestionProvider(value?.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList());
                if (StaffReqLst != null)
                    System.Diagnostics.Debug.WriteLine("####StaffReqLst" + StaffReqLst.Count().ToString() + cmbStaffReqText);
            }
        }

        private GetAgentAuthListsResult __selectedAssistantBooker;

        public GetAgentAuthListsResult SelectedAssistantBooker {
            get { return this.__selectedAssistantBooker; }
            set {
                // 初始化時，不執行自動關聯
                if (Set(() => SelectedAssistantBooker, ref __selectedAssistantBooker, value) && !this.IsInitState) {
                    if (__selectedAssistantBooker != null) {
                        wAssistantBooker = __selectedAssistantBooker.wCName;
                        wAssistantBookerId = __selectedAssistantBooker.wAgentCodeIn;
                        if (!string.IsNullOrEmpty(wAssistantBookerId)) {
                            GetAgentAuthListDtl_ByAgentCodeIn_ShareRp agentAuthListDtl = __repository.GetAgentAuthListDtl_ByAgentCodeIn(new GetAgentAuthListDtl_ByAgentCodeIn_ShareRt { pAgentCodeIn = wAssistantBookerId, bLangCd = LoginInfo.wUsrSysLang });
                            if (agentAuthListDtl.msg.Equals("OK") && agentAuthListDtl.wRecordCount > 0) {
                                wAssistantBookerPhn = string.IsNullOrEmpty(wAssistantBookerPhn) ? agentAuthListDtl.wLst[0].wTel : wAssistantBookerPhn;
                            }
                        }
                    }
                }
            }
        }

        private GetAgentAuthListsResult __selectedClientRequest;

        public GetAgentAuthListsResult SelectedClientRequest {
            get { return this.__selectedClientRequest; }
            set {
                Set(() => SelectedClientRequest, ref __selectedClientRequest, value);
                if (__selectedClientRequest != null) {
                    wClientRequestedName = __selectedClientRequest.wCName;
                    wClientRequested = __selectedClientRequest.wAgentCodeIn;
                }
            }
        }

        private GetAgentAuthListsResult __selectedDebitClientRequest;

        public GetAgentAuthListsResult SelectedDebitClientRequest {
            get { return this.__selectedDebitClientRequest; }
            set {
                Set(() => SelectedDebitClientRequest, ref __selectedDebitClientRequest, value);
                if (__selectedDebitClientRequest != null) {
                    wDebitClientAccountName = __selectedDebitClientRequest.wCName;
                    wDebitClientAccount = __selectedDebitClientRequest.wAgentCodeIn;
                }
            }
        }

        private bool __isEditMode = false;

        public bool IsEditMode {
            get { return this.__isEditMode; }
            set {
                Set(() => IsEditMode, ref __isEditMode, value);
            }
        }

        private GetUsers_ByDeptResult __selectedStaffRequested;

        public GetUsers_ByDeptResult SelectedStaffRequested {
            get { return this.__selectedStaffRequested; }
            set {
                Set(() => SelectedStaffRequested, ref __selectedStaffRequested, value);
                if (__selectedStaffRequested != null) {
                    wStaffRequestedName = __selectedStaffRequested.wCName;
                    wStaffRequested = __selectedStaffRequested.RowID.ToString();
                    if (!string.IsNullOrEmpty(wStaffRequested) && __tmpStaffReqLst != null && !IsEditMode) {
                        if (__tmpStaffReqLst.FirstOrDefault(obj => obj.RowID == __selectedStaffRequested.RowID) != null) {
                            wAssistantBooker = __tmpStaffReqLst.FirstOrDefault(obj => obj.RowID == __selectedStaffRequested.RowID).wCName;
                            string _assistantBookerPhn = __tmpStaffReqLst.FirstOrDefault(obj => obj.RowID == __selectedStaffRequested.RowID).wPrivateTel;
                            if (!string.IsNullOrWhiteSpace(_assistantBookerPhn)) {
                                wAssistantBookerPhn = _assistantBookerPhn;
                            } else {
                                wAssistantBookerPhn = string.Empty;
                            }
                            ComboText = wAssistantBooker;
                        }
                    }
                    IsEditMode = false;
                } else {
                    wAssistantBooker = string.Empty;
                    wAssistantBookerPhn = string.Empty;
                    ComboText = string.Empty;
                }
            }
        }

        private ObservableCollection<Option> __departmentLst;

        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentLst; }
            set {
                Set(() => DepartmentLst, ref __departmentLst, value);
            }
        }

        private ObservableCollection<Option> __debitClientAccountLst;

        public ObservableCollection<Option> DebitClientAccountLst {
            get { return this.__debitClientAccountLst; }
            set {
                Set(() => DebitClientAccountLst, ref __debitClientAccountLst, value);
            }
        }

        private ObservableCollection<Option> __staffLst;

        public ObservableCollection<Option> StaffLst {
            get { return this.__staffLst; }
            set {
                Set(() => StaffLst, ref __staffLst, value);
            }
        }

        private long __wEventCodeRid;

        public long wEventCodeRid {
            get { return this.__wEventCodeRid; }
            set {
                if (Set(() => wEventCodeRid, ref __wEventCodeRid, value)) {
                    this.SelectedEventCode = this.EventCodeLst?.FirstOrDefault(item => item.Key == this.wEventCodeRid.ToString());
                }
            }
        }

        private List<Option> __eventCodeLst;

        public List<Option> EventCodeLst {
            get { return this.__eventCodeLst; }
            set {
                Set(() => EventCodeLst, ref __eventCodeLst, value);
            }
        }

        private string __wDebitStrCounter;

        public string wDebitStrCounter {
            get { return this.__wDebitStrCounter; }
            set {
                Set(() => wDebitStrCounter, ref __wDebitStrCounter, value);
            }
        }

        private string __wReqStrCounter;

        public string wReqStrCounter {
            get { return this.__wReqStrCounter; }
            set {
                Set(() => wReqStrCounter, ref __wReqStrCounter, value);
            }
        }

        private string __wAccountRequested;

        public string wAccountRequested {
            get { return this.__wAccountRequested; }
            set {
                Set(() => wAccountRequested, ref __wAccountRequested, value);
            }
        }

        private string __wDebitAccount;

        public string wDebitAccount {
            get { return this.__wDebitAccount; }
            set {
                Set(() => wDebitAccount, ref __wDebitAccount, value);
            }
        }

        private string __wDebitAccountName;

        public string wDebitAccountName {
            get { return this.__wDebitAccountName; }
            set {
                Set(() => wDebitAccountName, ref __wDebitAccountName, value);
            }
        }

        private string __wAssistantBooker;

        public string wAssistantBooker {
            get { return this.__wAssistantBooker; }
            set {
                Set(() => wAssistantBooker, ref __wAssistantBooker, value);
            }
        }

        private string __wAssistantBookerId;

        public string wAssistantBookerId {
            get { return this.__wAssistantBookerId; }
            set {
                Set(() => wAssistantBookerId, ref __wAssistantBookerId, value);
            }
        }

        private string __wAssistantBookerPhn;

        public string wAssistantBookerPhn {
            get { return this.__wAssistantBookerPhn; }
            set {
                //string _pattern = @"\+{1}([0-9]{1,3})-[0-9]*$\;?";
                string _pattern1 = "^[0-9]*$";
                //if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern) && value.TakeWhile(c => c == '+').Count() == 1) {
                //    Set(() => wAssistantBookerPhn, ref __wAssistantBookerPhn, value);
                if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern1))
                    CRM.Share.Helper.Utils.SetTelCountryCode(ref value);
                Set(() => wAssistantBookerPhn, ref __wAssistantBookerPhn, value);
                //} else {
                //    ShowMessage(DialogType.Warning, "Incorrect Phone format");
                //    Set(() => wAssistantBookerPhn, ref __wAssistantBookerPhn, "");
                //}
            }
        }

        private string __wClientRequested;

        public string wClientRequested {
            get { return this.__wClientRequested; }
            set {
                Set(() => wClientRequested, ref __wClientRequested, value);
            }
        }

        private string __wClientRequestedName;

        public string wClientRequestedName {
            get { return this.__wClientRequestedName; }
            set {
                Set(() => wClientRequestedName, ref __wClientRequestedName, value);
            }
        }

        private string __wDebitClientAccount;

        public string wDebitClientAccount {
            get { return this.__wDebitClientAccount; }
            set {
                Set(() => wDebitClientAccount, ref __wDebitClientAccount, value);
            }
        }

        private string __wDebitClientAccountName;

        public string wDebitClientAccountName {
            get { return this.__wDebitClientAccountName; }
            set {
                Set(() => wDebitClientAccountName, ref __wDebitClientAccountName, value);
            }
        }

        private string __wOwnerCode;

        public string wOwnerCode {
            get { return string.IsNullOrWhiteSpace(__wOwnerCode) ? string.Empty : __wOwnerCode; }
            set {
                Set(() => wOwnerCode, ref __wOwnerCode, value);
            }
        }

        private string __wOwnerName;

        public string wOwnerName {
            get { return this.__wOwnerName; }
            set {
                Set(() => wOwnerName, ref __wOwnerName, value);
                if (!string.IsNullOrEmpty(value) && OwnerLst != null && !IsInitState) {
                    var _q = OwnerLst.Where(q => q.wCName == value);
                    if (_q.Any()) {
                        wOwnerCode = _q.Select(q => q.wAgentCodeIn).FirstOrDefault();
                        wOwnerAuthTelephone = _q.Select(q => q.wTel).FirstOrDefault();
                    }
                }
            }
        }

        private string __wStaffRequested;

        public string wStaffRequested {
            get { return this.__wStaffRequested; }
            set {
                Set(() => wStaffRequested, ref __wStaffRequested, value);
            }
        }

        private string __wStaffRequestedName;

        public string wStaffRequestedName {
            get { return this.__wStaffRequestedName; }
            set {
                Set(() => wStaffRequestedName, ref __wStaffRequestedName, value);
            }
        }

        private ICommand _getStaffRequestedCommand;

        public ICommand GetStaffRequestedCommand {
            get {
                if (_getStaffRequestedCommand == null) {
                    _getStaffRequestedCommand = new RelayCommand<object>((param) => OnGetStaffRequestedCommand((param as string)));
                }
                return _getStaffRequestedCommand;
            }
        }

        //private ICommand __requestStaffFocusCommand;
        //public ICommand RequestStaffFocusCommand {
        //    get {
        //        if (__requestStaffFocusCommand == null)
        //            __requestStaffFocusCommand = new RelayCommand<object>(param => { if (param is bool) IsFocusingRequestStaff = ((bool)param); }, param => false);

        //        return _getStaffRequestedCommand;
        //    }
        //}

        private ICommand __getOwnerCommand;

        public ICommand GetOwnerCommand {
            get {
                if (__getOwnerCommand == null) {
                    __getOwnerCommand = new RelayCommand<object>((param) => OnGetOwnerCommand());
                }
                return __getOwnerCommand;
            }
        }

        public void OnGetOwnerCommand() {
            if (!string.IsNullOrWhiteSpace(cmbOwnerText) && OwnerLst != null && OwnerLst.Count > 0) {
                if (OwnerLst.Where(obj => obj.wCName.ToLower() == cmbOwnerText.ToLower()).ToList().Count == 0) {
                    wOwnerName = string.Empty;
                    wOwnerCode = string.Empty;
                    cmbOwnerText = string.Empty;
                }
            }

            if (string.IsNullOrWhiteSpace(cmbOwnerText) || OwnerLst == null) {
                wOwnerName = string.Empty;
                wOwnerCode = string.Empty;
                cmbOwnerText = string.Empty;
            }
        }

        public void OnGetStaffRequestedCommand(string pInputStaffRequested) {

            //if (!string.IsNullOrWhiteSpace(cmbStaffReqText) && __tmpStaffReqLst != null && __tmpStaffReqLst.Count > 0) {
            //    if (__tmpStaffReqLst.Where(obj => obj.wCName.ToLower() == cmbStaffReqText.ToLower()).ToList().Count == 0) {
            //        StaffReqLst.Clear();
            //        wStaffRequestedName = string.Empty;
            //        wStaffRequested = string.Empty;
            //        cmbStaffReqText = string.Empty;
            //        ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
            //    }
            //}

            //if (string.IsNullOrWhiteSpace(cmbStaffReqText) || __tmpStaffReqLst == null) {
            //    if (StaffReqLst != null) { StaffReqLst.Clear(); }
            //    wStaffRequestedName = string.Empty;
            //    wStaffRequested = string.Empty;
            //    cmbStaffReqText = string.Empty;
            //    ShowMessage(DialogType.Warning, Lang.wStaffRequestedNotExists);
            //}
        }

        private ICommand _getClientRequestedCommand;

        public ICommand GetClientRequestedCommand {
            get {
                if (_getClientRequestedCommand == null) {
                    _getClientRequestedCommand = new RelayCommand<object>((param) => OnGetClientRequestedCommand((param as string)));
                }
                return _getClientRequestedCommand;
            }
        }

        public void OnGetClientRequestedCommand(string pInputClientRequested) {
            if (!string.IsNullOrWhiteSpace(cmbClientText) && ClientRequestLst != null && ClientRequestLst.Count == 0) {
                wClientRequestedName = string.Empty;
                wClientRequested = string.Empty;
                cmbClientText = string.Empty;
                ShowMessage(DialogType.Caution, Lang.wClientRequestedNotExists);
            }

            if (string.IsNullOrWhiteSpace(cmbClientText) || ClientRequestLst == null) {
                wClientRequestedName = string.Empty;
                wClientRequested = string.Empty;
                cmbClientText = string.Empty;
                ShowMessage(DialogType.Caution, Lang.wClientRequestedNotExists);
            }
        }

        private ICommand _getDebitClientRequestedCommand;

        public ICommand GetDebitClientRequestedCommand {
            get {
                if (_getDebitClientRequestedCommand == null) {
                    _getDebitClientRequestedCommand = new RelayCommand<object>((param) => OnGetDebitClientRequestedCommand((param as string)));
                }
                return _getDebitClientRequestedCommand;
            }
        }

        public void OnGetDebitClientRequestedCommand(string pInputDebitClientRequested) {
            if (string.IsNullOrWhiteSpace(cmbDebitClientText)) {
                wDebitClientAccountName = string.Empty;
                wDebitClientAccount = string.Empty;
                cmbDebitClientText = string.Empty;
            }

            if (!string.IsNullOrWhiteSpace(cmbDebitClientText) && DebitClientReqLst != null && DebitClientReqLst.Count == 0) {
                wDebitClientAccountName = string.Empty;
                wDebitClientAccount = string.Empty;
                cmbDebitClientText = string.Empty;
                ShowMessage(DialogType.Warning, Lang.wDebitClientRequestedNotExists);
            }

            if (!string.IsNullOrWhiteSpace(cmbDebitClientText) && DebitClientReqLst == null) {
                wDebitClientAccountName = string.Empty;
                wDebitClientAccount = string.Empty;
                cmbDebitClientText = string.Empty;
                ShowMessage(DialogType.Warning, Lang.wDebitClientRequestedNotExists);
            }
        }

        private string __wDepartmentRequested;

        public string wDepartmentRequested {
            get { return this.__wDepartmentRequested; }
            set {
                if (__wDepartmentRequested == value)
                    return;

                Set(() => wDepartmentRequested, ref __wDepartmentRequested, value);
                if (!IsUpdate) {
                    if (!string.IsNullOrEmpty(__wDepartmentRequested)) {
                        var temp = Common.GetUsers_ByDept(__wDepartmentRequested, "ACTIVE", LoginInfo.wUsrSysLang); //__repository.GetUsers_ByDept(new GetUsers_ByDept_ShareRt { pDept = __wDepartmentRequested, pStatus = "ACTIVE", bLangCd = LoginInfo.wUsrSysLang });
                        if (temp != null && temp.Count() > 0) {
                            StaffReqLst = temp;
                            __tmpStaffReqLst = StaffReqLst.Select(s => s).ToList();
                        }
                    } else {
                        StaffReqLst = new List<GetUsers_ByDeptResult>();
                        __tmpStaffReqLst = new List<GetUsers_ByDeptResult>();
                        wStaffRequestedName = string.Empty;
                        wStaffRequested = string.Empty;
                    }
                }
                if (!string.IsNullOrEmpty(__wDepartmentRequested)) {
                    var tempMUsersLists = Common.GetUsers_ByDept(__wDepartmentRequested, "ACTIVE", LoginInfo.wUsrSysLang); //__repository.GetUsers_ByDept(new GetUsers_ByDept_ShareRt { pDept = __wDepartmentRequested, pStatus = "ACTIVE", bLangCd = LoginInfo.wUsrSysLang });
                    if (tempMUsersLists != null && tempMUsersLists.Count() > 0) {
                        StaffReqLst = tempMUsersLists;
                        __tmpStaffReqLst = StaffReqLst.Select(s => s).ToList();
                    }
                    var tempAllUsersLists = Common.GetUsers_ByDept(__wDepartmentRequested, "", LoginInfo.wUsrSysLang); //__repository.GetUsers_ByDept(new GetUsers_ByDept_ShareRt { pDept = __wDepartmentRequested, pStatus = "", bLangCd = LoginInfo.wUsrSysLang });
                    if (tempAllUsersLists != null && tempAllUsersLists.Count() > 0) {
                        __AllStaffReqLst = tempAllUsersLists;
                    }
                }
            }
        }

        private bool __isEnableActReqDetail;

        public bool IsEnableActReqDetail {
            get { return this.__isEnableActReqDetail; }
            set {
                Set(() => IsEnableActReqDetail, ref __isEnableActReqDetail, value);
            }
        }

        private bool __isEnableClientReqDetail;

        public bool IsEnableClientReqDetail {
            get { return this.__isEnableClientReqDetail; }
            set {
                Set(() => IsEnableClientReqDetail, ref __isEnableClientReqDetail, value);
            }
        }

        private GetAgentAuthList_AgentCode_ShareRp __accountRequestAgentLst;

        public GetAgentAuthList_AgentCode_ShareRp AccountRequestAgentLst {
            get { return this.__accountRequestAgentLst; }
            set {
                Set(() => AccountRequestAgentLst, ref __accountRequestAgentLst, value);
            }
        }

        private GetAgentAuthList_AgentCode_ShareRp __debitAccountRequestLst;

        public GetAgentAuthList_AgentCode_ShareRp DebitAccountRequestLst {
            get { return this.__debitAccountRequestLst; }
            set {
                Set(() => DebitAccountRequestLst, ref __debitAccountRequestLst, value);
            }
        }

        private GetAgentAuthLists_ShareRp __agentAuthLists;

        public GetAgentAuthLists_ShareRp AgentAuthLists {
            get { return this.__agentAuthLists; }
            set {
                Set(() => AgentAuthLists, ref __agentAuthLists, value);
            }
        }

        private GetUsers_ByDept_ShareRp __AllUsersLists;
        private GetUsers_ByDept_ShareRp __mUsersLists;

        public GetUsers_ByDept_ShareRp MUsersLists {
            get { return this.__mUsersLists; }
            set {
                Set(() => MUsersLists, ref __mUsersLists, value);
            }
        }

        private bool __isEnable;

        public bool IsEnable {
            get { return this.__isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
            }
        }

        private bool __isUpdate;

        public bool IsUpdate {
            get { return this.__isUpdate; }
            set {
                Set(() => IsUpdate, ref __isUpdate, value);
            }
        }

        private bool __isDebitServiceCounterEnable = true;

        public bool IsDebitServiceCounterEnable {
            get { return this.__isDebitServiceCounterEnable; }
            set {
                Set(() => IsDebitServiceCounterEnable, ref __isDebitServiceCounterEnable, value);
            }
        }

        private bool __isReqServiceCounterEnable = true;

        public bool IsReqServiceCounterEnable {
            get { return this.__isReqServiceCounterEnable; }
            set {
                Set(() => IsReqServiceCounterEnable, ref __isReqServiceCounterEnable, value);
            }
        }

        private bool __isAccReqEnable = true;

        public bool IsAccReqEnable {
            get { return this.__isAccReqEnable; }
            set {
                Set(() => IsAccReqEnable, ref __isAccReqEnable, value);
            }
        }

        private bool __isAsstBookerEnable;

        public bool IsAsstBookerEnable {
            get { return this.__isAsstBookerEnable; }
            set {
                Set(() => IsAsstBookerEnable, ref __isAsstBookerEnable, value);
            }
        }

        private bool __isAsstBookerPhoneEnable;

        public bool IsAsstBookerPhoneEnable {
            get { return this.__isAsstBookerPhoneEnable; }
            set {
                Set(() => IsAsstBookerPhoneEnable, ref __isAsstBookerPhoneEnable, value);
            }
        }

        private bool __isClientReqEnable;

        public bool IsClientReqEnable {
            get { return this.__isClientReqEnable; }
            set {
                Set(() => IsClientReqEnable, ref __isClientReqEnable, value);
            }
        }

        private bool __isDebitClientEnable;

        public bool IsDebitClientEnable {
            get { return this.__isDebitClientEnable; }
            set {
                Set(() => IsDebitClientEnable, ref __isDebitClientEnable, value);
            }
        }

        private bool __isOwnerEnable;

        public bool IsOwnerEnable {
            get { return this.__isOwnerEnable; }
            set {
                Set(() => IsOwnerEnable, ref __isOwnerEnable, value);
            }
        }

        private bool __isDeptReqEnable = true;

        public bool IsDeptReqEnable {
            get { return this.__isDeptReqEnable; }
            set {
                Set(() => IsDeptReqEnable, ref __isDeptReqEnable, value);
            }
        }

        private bool __isStaffReqEnable = true;

        public bool IsStaffReqEnable {
            get { return this.__isStaffReqEnable; }
            set {
                Set(() => IsStaffReqEnable, ref __isStaffReqEnable, value);
            }
        }

        private bool __isDebitAgentEnabled;

        public bool IsDebitAgentEnabled {
            get { return this.__isDebitAgentEnabled; }
            set {
                Set(() => IsDebitAgentEnabled, ref __isDebitAgentEnabled, value);
            }
        }

        private Visibility __isVisibleDebitAccount;

        public Visibility IsVisibleDebitAccount {
            get { return this.__isVisibleDebitAccount; }
            set {
                Set(() => IsVisibleDebitAccount, ref __isVisibleDebitAccount, value);
            }
        }

        private bool __isOwnerShow = false;

        public bool IsOwnerShow {
            get { return this.__isOwnerShow; }
            set {
                Set(() => IsOwnerShow, ref __isOwnerShow, value);
            }
        }


        private bool __isVisibleEventCode;

        public bool IsVisibleEventCode {
            get { return this.__isVisibleEventCode; }
            set {
                Set(() => IsVisibleEventCode, ref __isVisibleEventCode, value);
                LoadEventCode();
            }
        }

        #endregion "getters and setters"

        #region Function

        private async void LoadEventCode() {
            List<Option> _eventCodeLst = new List<Option>();
            _eventCodeLst.Add(new Option { Title = string.Empty, Key = " " });
            GetEventCodeList_ShareRp _rp = await __repository.GetEventCodeListAsync(new GetEventCodeList_ShareRt() { pStatus = string.Empty, pLangCd = LoginInfo.wUsrSysLang });
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0 && _rp.wLst.Count() > 0) {
                foreach (GetEventCodeListResult result in _rp.wLst.Where(item => item.wStatus == 'A'))
                    _eventCodeLst.Add(new Option { Title = result.wEventCode + " - " + result.Name, Key = result.RowID.ToString() });
            }
            EventCodeLst = _eventCodeLst;

            this.SelectedEventCode = this.EventCodeLst?.FirstOrDefault(item => item.Key == this.wEventCodeRid.ToString());
        }

        private void SearchDebitAccountInfo() {
            GetAgentAuthList_ByCName_ShareRp authList = __repository.GetAgentAuthList_ByCName(new GetAgentAuthList_ByCName_ShareRt() { pCName = wDebitAccountName, pType = "Auth", bLangCd = LoginInfo.wUsrSysLang });
            if (authList != null && authList.wLst != null && authList.wLst.Length > 0) {
                wDebitAccount = authList.wLst[0].wAgentCodeIn;
            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgInvalidDebitAccount);
                return;
            }
        }

        private void SearchAssistantBrokerInfo() {
            GetAgentAuthList_ByCName_ShareRp authList = __repository.GetAgentAuthList_ByCName(new GetAgentAuthList_ByCName_ShareRt() { pCName = wAssistantBooker, pType = "Auth", bLangCd = LoginInfo.wUsrSysLang });
            if (authList != null && authList.wLst != null && authList.wLst.Length > 0) {
                wAssistantBooker = authList.wLst[0].wCName;
                wAssistantBookerPhn = authList.wLst[0].wTel;
            } else {
                wAssistantBookerPhn = string.Empty;
                ShowMessage(DialogType.Caution, Lang.global_msgInvalidAssistantBroker);
                return;
            }
        }

        private void SearchDebitClientAccountInfo() {
            GetAgentAuthList_ByCName_ShareRp authList = __repository.GetAgentAuthList_ByCName(new GetAgentAuthList_ByCName_ShareRt() { pCName = wDebitClientAccountName, pType = "Auth", bLangCd = LoginInfo.wUsrSysLang });
            if (authList != null && authList.wLst != null && authList.wLst.Length > 0) {
                wDebitClientAccount = authList.wLst[0].wAgentCodeIn;
            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgInvalidDebitClientRequested);
                return;
            }
        }

        private void SearchStaffRequestedInfo() {
            GetAgentAuthList_ByCName_ShareRp authList = __repository.GetAgentAuthList_ByCName(new GetAgentAuthList_ByCName_ShareRt() { pCName = wStaffRequestedName, pType = "Auth", bLangCd = LoginInfo.wUsrSysLang });
            if (authList != null && authList.wLst != null && authList.wLst.Length > 0) {
                wStaffRequested = authList.wLst[0].wAgentCodeIn;
            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgInvalidStaffRequested);
                return;
            }
        }

        private void SwitchDepositAmt() {
            IsEnableDepositAmt = !IsEnableDepositAmt;
        }

        private void LoadData() {
            IsBusy = true;
            try {
                LoadServiceCounter();
                LoadDepartment();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        public void LoadData(bool isUpdate) {
            IsBusy = true;
            try {
                List<Task> _taskList = new List<Task>();
                _taskList.Add(Task.Factory.StartNew(() => LoadServiceCounter()));
                _taskList.Add(Task.Factory.StartNew(() => LoadDepartment()));
                Task.WaitAll(_taskList.ToArray());

                List<Task> _taskList2 = new List<Task>();
                _taskList2.Add(Task.Factory.StartNew(() => LoadStaffFollwed()));

                if (!isUpdate) {
                    _taskList2.Add(Task.Factory.StartNew(() => LoadAgentAuthLists()));
                    _taskList2.Add(Task.Factory.StartNew(() => LoadRequestedClients()));
                }

                Task.WaitAll(_taskList2.ToArray());
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadServiceCounter() {
            ObservableCollection<Option> _strCounterList = new ObservableCollection<Option>();
            IsVisible = true;
            if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                foreach (mServiceCounterModel result in SysInfo.mServiceCounter.ToList()) {
                    _strCounterList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
                }
            }
            ServiceCountLst = _strCounterList;
            wReqStrCounter = LoginInfo.wServiceCounterRid.ToString();
            wDebitStrCounter = LoginInfo.wServiceCounterRid.ToString();

            if (_strCounterList.Count > 0) {
                SelectedRequestedStrCounter = SelectedDebitStrCounter = _strCounterList.Where(item => item.Key == wReqStrCounter).FirstOrDefault();
            }

            if (!string.IsNullOrEmpty(wReqStrCounter))
                _oldStrValues.pReqCounterRid = Convert.ToInt64(wReqStrCounter);
            if (!string.IsNullOrEmpty(wDebitStrCounter))
                _oldStrValues.pDebitCounterRid = Convert.ToInt64(wDebitStrCounter);

            _oldStrValues.pApprovalAgentCodeIn = wOwnerCode;
        }

        private void LoadDepartment() {
            DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCode);

            // Do not show the first element by default.
            if (DepartmentLst.Count > 0) {
                if (DepartmentLst.Where(w => w.Key == LoginInfo.wDept).Any())
                    SelectedDepartment = DepartmentLst.Where(w => w.Key == LoginInfo.wDept).FirstOrDefault();
                else
                    SelectedDepartment = DepartmentLst[0];
                _oldStrValues.pReqDepartment = SelectedDepartment.Key;
            }
        }

        private void GetAssistantBookerPhoneNo() {
            if (AccountRequestAgentLst != null && AccountRequestAgentLst.msg.Equals("OK") && AccountRequestAgentLst.wRecordCount > 0) {
                wAssistantBookerPhn = (from obj in AccountRequestAgentLst.wLst where obj.wAgentCodeIn == wAssistantBooker select obj.wTel).FirstOrDefault();
            }
        }

        private void LoadAgentAuthLists() {
            __tmpassistantBookerLst = new List<GetAgentAuthListsResult>();
            __tmpClientRequestLst = new List<GetAgentAuthListsResult>();
            __tmpDebitClientReqLst = new List<GetAgentAuthListsResult>();
            __tmpOwnerLst = new List<GetAgentAuthList_ByAgentCodeInResult>();
        }

        private void LoadRequestedClients() {
            var tempMUsersLists = Common.GetUsers_ByDept(wDepartmentRequested, "ACTIVE", LoginInfo.wUsrSysLang); //__repository.GetUsers_ByDept(new GetUsers_ByDept_ShareRt { pDept = wDepartmentRequested, pStatus = "ACTIVE", bLangCd = LoginInfo.wUsrSysLang });
            if (tempMUsersLists != null && tempMUsersLists.Count() > 0) {
                StaffReqLst = tempMUsersLists;
                __tmpStaffReqLst = StaffReqLst.Select(s => s).ToList();
            }
        }

        #endregion Function

        #region Event

        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "AgentData") {
                if (sender != null) {
                    if (UcAgentVM.AgentData != null && UcAgentVM.AgentData.wAgentCodeIn != null) {
                        wAccountRequested = UcAgentVM.AgentData.wAgentCodeIn;

                        AccountRequestAgentLst = __repository.GetAgentAuthList_AgentCode(new GetAgentAuthList_AgentCode_ShareRt() { pAgentCode = UcAgentVM.AgentData.wAgentCodeIn, bLangCd = LoginInfo.wUsrSysLang });
                        if (AccountRequestAgentLst.msg.Equals("OK")) {
                            //Get the account owner
                            GetAgentAuthList_ByAgentCodeInResult accountOwner = AccountRequestAgentLst.wLst.Where(obj => obj.wAuthIdentity == AUTH_IDENTITY.OWNER).FirstOrDefault();
                            string _accountOwnerName = (accountOwner != null && !string.IsNullOrWhiteSpace(accountOwner.wCName)) ? accountOwner.wCName : string.Empty;

                            //Assistant Booker
                            var _filteredList = AccountRequestAgentLst.wLst.Where(q => q.wAuthIdentity != AUTH_IDENTITY.ASSISTANT &&
                                q.wAuthIdentity != AUTH_IDENTITY.MARKETNG && q.wAuthIdentity != AUTH_IDENTITY.DIRECTOR);
                            AssistantBookerLst = new ObservableCollection<ShareService.GetAgentAuthListsResult>();
                            AssistantBookerLst.Clear();

                            //不能在非UI线程更改绑定集合
                            Utils.Invoke(() => {
                                foreach (var agent in _filteredList) {
                                    AssistantBookerLst.Add(new GetAgentAuthListsResult() { wAgentCodeIn = agent.wAgentCodeIn, wCName = agent.wCName, wAuthIdentity = agent.wAuthIdentity });
                                }
                            });

                            if (__tmpassistantBookerLst != null)
                                __tmpassistantBookerLst.Clear();
                            __tmpassistantBookerLst = AssistantBookerLst.ToList();
                            ComboText = string.Empty;
                            wAssistantBooker = string.Empty;
                            wAssistantBookerPhn = string.Empty;
                            if (!string.IsNullOrWhiteSpace(_accountOwnerName)) {
                                ComboText = (!String.IsNullOrWhiteSpace(ComboText)) ? ComboText : accountOwner.wCName;
                                wAssistantBooker = (!String.IsNullOrWhiteSpace(ComboText)) ? wAssistantBooker : accountOwner.wCName;
                                wAssistantBookerPhn = (!String.IsNullOrWhiteSpace(wAssistantBookerPhn)) ? wAssistantBookerPhn : accountOwner.wTel;
                            }

                            // Client Requested
                            ClientRequestLst = new ObservableCollection<ShareService.GetAgentAuthListsResult>();
                            foreach (var agent in _filteredList) {
                                ClientRequestLst.Add(new GetAgentAuthListsResult() { wAgentCodeIn = agent.wAgentCodeIn, wCName = agent.wCName, wAuthIdentity = agent.wAuthIdentity });
                            }
                            if (__tmpClientRequestLst != null)
                                __tmpClientRequestLst.Clear();
                            __tmpClientRequestLst = ClientRequestLst.ToList();

                            if (!string.IsNullOrWhiteSpace(_accountOwnerName)) {
                                cmbClientText = accountOwner.wCName;
                                wClientRequested = accountOwner.wAgentCodeIn;
                                wClientRequestedName = accountOwner.wCName;
                            } else {
                                cmbClientText = string.Empty;
                                wClientRequested = string.Empty;
                                wClientRequestedName = string.Empty;
                            }

                            // Debit Client Account Name
                            if (UcAgentVM1.AgentData != null && UcAgentVM1.wIsEnabled && string.IsNullOrEmpty(UcAgentVM1.AgentData.wAgentCode)) {
                                DebitClientReqLst = new ObservableCollection<GetAgentAuthListsResult>();
                                DebitClientReqLst.Clear();
                                foreach (var agent in _filteredList) {
                                    DebitClientReqLst.Add(new GetAgentAuthListsResult() { wAgentCodeIn = agent.wAgentCodeIn, wCName = agent.wCName, wAuthIdentity = agent.wAuthIdentity });
                                }
                                if (__tmpDebitClientReqLst != null)
                                    __tmpDebitClientReqLst.Clear();
                                __tmpDebitClientReqLst = DebitClientReqLst.ToList();

                                if (!string.IsNullOrWhiteSpace(_accountOwnerName)) {
                                    cmbDebitClientText = (!string.IsNullOrWhiteSpace(wDebitClientAccountName)) ? cmbDebitClientText : accountOwner.wCName;
                                    wDebitClientAccountName = (!string.IsNullOrWhiteSpace(wDebitClientAccountName)) ? wDebitClientAccountName : accountOwner.wCName;
                                    wDebitClientAccount = (!string.IsNullOrWhiteSpace(wDebitClientAccountName)) ? wDebitClientAccount : accountOwner.wAgentCodeIn;
                                } else {
                                    cmbDebitClientText = string.Empty;
                                    wDebitClientAccountName = string.Empty;
                                    wDebitClientAccount = string.Empty;
                                }
                            }


                            Application.Current.Dispatcher.Invoke(() => {
                                if (OwnerLst != null) OwnerLst.Clear();
                                OwnerLst = new ObservableCollection<GetAgentAuthList_ByAgentCodeInResult>(_filteredList);
                                __tmpOwnerLst = OwnerLst.ToList();
                            });

                            if (!IsInitState) {
                                if (!string.IsNullOrWhiteSpace(_accountOwnerName)) {
                                    wOwnerName = accountOwner.wCName;
                                    wOwnerCode = accountOwner.wAgentCodeIn;
                                    cmbOwnerText = accountOwner.wCName;
                                } else {
                                    wOwnerName = string.Empty;
                                    wOwnerCode = string.Empty;
                                    cmbOwnerText = string.Empty;
                                }
                            }
                        }
                        if (UcAgentVM1.wIsEnabled) {
                            UcAgentVM1.AgentData = UcAgentVM.AgentData;
                            wDebitAccountName = UcAgentVM.AgentData.wCName;
                            wDebitAccount = UcAgentVM.AgentData.wAgentCodeIn;
                        }

                        if (!IsInitState)
                            LoadDeptStaffFollwed();

                        EnableFields();
                    } else {
                        wAssistantBooker = string.Empty;
                        wAssistantBookerPhn = string.Empty;
                        wDebitAccountName = string.Empty;
                    }
                } else {
                    wAssistantBooker = string.Empty;
                    wAssistantBookerPhn = string.Empty;
                    wDebitAccountName = string.Empty;

                    DisableFields();
                }
                //控制確認戶主/授權人显示和隐藏
                if (UcAgentVM?.AgentData?.wType != "AGENT") {
                    IsOwnerShow = true;
                } else {
                    IsOwnerShow = false;
                }
            }
        }

        private void UcAgentVM1_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "AgentData") {
                if (sender != null) {
                    if (UcAgentVM1.AgentData != null && UcAgentVM1.AgentData.wAgentCodeIn != null) {
                        IsEnableClientReqDetail = true;
                        wDebitAccount = UcAgentVM1.AgentData.wAgentCodeIn;
                        wDebitAccountName = UcAgentVM1.AgentData.wCName;
                        DebitAccountRequestLst = __repository.GetAgentAuthList_AgentCode(new GetAgentAuthList_AgentCode_ShareRt() { pAgentCode = UcAgentVM1.AgentData.wAgentCodeIn, bLangCd = LoginInfo.wUsrSysLang });
                        if (DebitAccountRequestLst.msg.Equals("OK") && DebitAccountRequestLst.wRecordCount > 0) {
                            GetAgentAuthList_ByAgentCodeInResult accountOwner = DebitAccountRequestLst.wLst.Where(obj => obj.wAuthIdentity == AUTH_IDENTITY.OWNER).FirstOrDefault();
                            string accountOwnerName = (accountOwner != null && !string.IsNullOrWhiteSpace(accountOwner.wCName)) ? accountOwner.wCName : string.Empty;
                            var filterDebitAccList = DebitAccountRequestLst.wLst.Where(q => q.wCName == DebitAccountRequestLst.wLst[0].wCName
                                && q.wAuthIdentity != AUTH_IDENTITY.ASSISTANT && q.wAuthIdentity != AUTH_IDENTITY.MARKETNG && q.wAuthIdentity != AUTH_IDENTITY.DIRECTOR);
                            DebitClientReqLst = new ObservableCollection<ShareService.GetAgentAuthListsResult>();
                            DebitClientReqLst.Clear();
                            foreach (var agent in filterDebitAccList) {
                                DebitClientReqLst.Add(new GetAgentAuthListsResult() { wAgentCodeIn = agent.wAgentCodeIn, wCName = agent.wCName, wAuthIdentity = agent.wAuthIdentity });
                            }
                            if (__tmpDebitClientReqLst != null)
                                __tmpDebitClientReqLst.Clear();
                            __tmpDebitClientReqLst = DebitClientReqLst.ToList();

                            if (!string.IsNullOrWhiteSpace(accountOwnerName)) {
                                cmbDebitClientText = accountOwner.wCName;
                                wDebitClientAccountName = accountOwner.wCName;
                                wDebitClientAccount = accountOwner.wAgentCodeIn;
                            } else {
                                cmbDebitClientText = string.Empty;
                                wDebitClientAccountName = string.Empty;
                                wDebitClientAccount = string.Empty;
                            }
                        }
                    } else {
                        IsEnableClientReqDetail = false;
                    }
                }
            }
        }

        private void EnableFields() {
            IsAsstBookerEnable = true;
            IsAsstBookerPhoneEnable = true;
            IsClientReqEnable = true;
            IsDebitClientEnable = true;
            IsOwnerEnable = true;
        }

        public void DisableFields() {
            //IsAsstBookerEnable = false;
            //IsAsstBookerPhoneEnable = false;
            //IsClientReqEnable = false;
            UcAgentVM1.wIsEnabled = false;
            IsDebitClientEnable = false;
            IsDebitServiceCounterEnable = false;
            //IsOwnerEnable = false;
            IsEnableDepositAmt = false;
        }

        public void SetServiceCounterAndAccount(long pDebitCounterRid, long pReqCounterRid, string pReqAgentCodeIn, string pDebitAgentCodeIn, string pAsstBooker,
                    string pAssBookerTel, long pReqCustomerRid, string pReqDepartment, long pReqUserRid, long pDebitCustomerRid, string pApprovalAgentCodeIn,
                    //long pEventCodeRid,
                    string pAsstBookerEmail = "", string pDeptFollwedCd = "", long pStaffFollowRid = -1, string pStaffTelephone = "", string pOwnerAuthTelephone = "", decimal pDepositAmt = 0, DateTime? pDepositDebitDt = null) {
            wDebitStrCounter = pDebitCounterRid.ToString();
            if (!string.IsNullOrEmpty(wDebitStrCounter) && DepartmentLst != null && DepartmentLst.Count > 0) {
                SelectedDebitStrCounter = ServiceCountLst.Where(dl => dl.Key == wDebitStrCounter).FirstOrDefault();
            }
            wReqStrCounter = pReqCounterRid.ToString();
            if (!string.IsNullOrEmpty(wReqStrCounter) && DepartmentLst != null && DepartmentLst.Count > 0) {
                SelectedRequestedStrCounter = ServiceCountLst.Where(dl => dl.Key == wReqStrCounter).FirstOrDefault();
            }
            wAccountRequested = pReqAgentCodeIn;
            wDebitAccount = pDebitAgentCodeIn;
            wClientRequested = pReqCustomerRid.ToString();

            wDepartmentRequested = pReqDepartment;
            if (!string.IsNullOrEmpty(pReqDepartment) && DepartmentLst != null && DepartmentLst.Count > 0) {
                SelectedDepartment = DepartmentLst.Where(dl => dl.Key == pReqDepartment).FirstOrDefault();
            }
            wStaffRequested = pReqUserRid.ToString();
            wDebitClientAccount = pDebitCustomerRid.ToString();
            wOwnerCode = pApprovalAgentCodeIn;

            string _commaSeparatedAgentCodeIn = string.Empty;
            if (!string.IsNullOrEmpty(pReqAgentCodeIn)) {
                _commaSeparatedAgentCodeIn += pReqAgentCodeIn + ",";
            }
            if (!string.IsNullOrEmpty(pDebitAgentCodeIn)) {
                _commaSeparatedAgentCodeIn += pDebitAgentCodeIn + ",";
            }
            if (!string.IsNullOrEmpty(wClientRequested)) {
                _commaSeparatedAgentCodeIn += wClientRequested + ",";
            }
            if ((!string.IsNullOrEmpty(wDebitClientAccount)) && (!wDebitClientAccount.Equals("0"))) {
                _commaSeparatedAgentCodeIn += wDebitClientAccount + ",";
            }
            if ((!string.IsNullOrEmpty(pApprovalAgentCodeIn)) && (!pApprovalAgentCodeIn.Equals("0"))) {
                _commaSeparatedAgentCodeIn += pApprovalAgentCodeIn + ",";
            }

            if (!string.IsNullOrEmpty(_commaSeparatedAgentCodeIn)) {
                _commaSeparatedAgentCodeIn = _commaSeparatedAgentCodeIn.Remove(_commaSeparatedAgentCodeIn.Length - 1);
            }
            UcAgentVM.wAgentCodeIn = pReqAgentCodeIn;
            UcAgentVM1.wAgentCodeIn = pDebitAgentCodeIn;

            GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp _rp = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt() { pAgentCodeIn = _commaSeparatedAgentCodeIn, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
            GetAgentAuthList_ByAgentCodeInForPassenger_ShareResult _result;

            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0 && _rp.wLst != null && _rp.wLst.Length > 0) {
                if (!string.IsNullOrEmpty(wClientRequested)) {
                    _result = _rp.wLst.Where(agentDetail => agentDetail.wAgentCodeIn == wClientRequested).FirstOrDefault();
                    if (_result != null) {
                        cmbClientText = _result.wCName;
                        wClientRequestedName = _result.wCName;
                        //因为代订人可以跟要求同事不一样，从服务器取到的数据，不就在此处对代订人再进行刷新，否则用户另外输入不一样的代订人会被覆盖或显示不出来
                        //SelectedAssistantBooker = AssistantBookerLst.Where(q => q.wAgentCodeIn == wClientRequested).FirstOrDefault();
                    } else {
                        cmbClientText = string.Empty;
                        wClientRequestedName = string.Empty;
                    }
                } else {
                    cmbClientText = string.Empty;
                    wClientRequestedName = string.Empty;
                }

                if ((!string.IsNullOrEmpty(wDebitClientAccount)) && (!wDebitClientAccount.Equals("0"))) {
                    _result = _rp.wLst.Where(agentDetail => agentDetail.wAgentCodeIn == wDebitClientAccount).FirstOrDefault();
                    if (_result != null) {
                        wDebitClientAccountName = _result.wCName;
                        cmbDebitClientText = _result.wCName;
                    } else {
                        cmbDebitClientText = string.Empty;
                        wDebitClientAccountName = string.Empty;
                    }
                } else {
                    cmbDebitClientText = string.Empty;
                    wDebitClientAccountName = string.Empty;
                }

                if ((!string.IsNullOrEmpty(pApprovalAgentCodeIn)) && (!pApprovalAgentCodeIn.Equals("0"))) {
                    _result = _rp.wLst.Where(agentDetail => agentDetail.wAgentCodeIn == pApprovalAgentCodeIn).FirstOrDefault();
                    if (_result != null) {
                        wOwnerName = _result.wCName;
                        cmbOwnerText = _result.wCName;
                    } else {
                        wOwnerName = string.Empty;
                        cmbOwnerText = string.Empty;
                    }
                } else {
                    wOwnerName = string.Empty;
                    cmbOwnerText = string.Empty;
                }
            }

            if ((!string.IsNullOrEmpty(wStaffRequested)) && (!wStaffRequested.Equals("0"))) {
                GetMUsr_ById_ShareRp _rpMUsr = __repository.GetMUsr_ById(new GetMUsr_ById_ShareRt() { pRowId = Convert.ToInt64(wStaffRequested), bLangCd = LoginInfo.wUsrSysLang });
                if (_rpMUsr.msg.Equals("OK") && _rpMUsr.wRecordCount > 0 && _rpMUsr.wLst != null && _rpMUsr.wLst.Length > 0) {
                    cmbStaffReqText = _rpMUsr.wLst[0].wCName;
                    wStaffRequestedName = _rpMUsr.wLst[0].wCName;
                    if (__AllStaffReqLst != null && __AllStaffReqLst.Count > 0 && !string.IsNullOrEmpty(wStaffRequestedName))
                        SelectedStaffReq = __AllStaffReqLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().Where(obj => obj.Key == wStaffRequestedName).FirstOrDefault();
                } else {
                    cmbStaffReqText = String.Empty;
                    wStaffRequestedName = string.Empty;
                }
            } else {
                cmbStaffReqText = string.Empty;
                wStaffRequestedName = string.Empty;
            }

            wAssistantBooker = pAsstBooker;
            ComboText = pAsstBooker;

            wAsstBookerEmail = pAsstBookerEmail;
            wDeptFollwedCd = pDeptFollwedCd;
            if (!string.IsNullOrEmpty(pDeptFollwedCd) && DepartmentLst != null && DepartmentLst.Count > 0) {
                FollowUpDeptCd = DepartmentLst.Where(dl => dl.Key == pDeptFollwedCd).FirstOrDefault();
            }

            if (StaffFollLst != null && StaffFollLst.Count > 0) {
                var _q = StaffFollLst.Where(obj => obj.RowID.Equals(pStaffFollowRid));
                if (_q.Any()) {
                    StaffFollwedText = _q.Select(q => q.wCName).FirstOrDefault();
                }
            }

            wStaffFollwedRid = pStaffFollowRid;
            //if (StaffFollLst != null && StaffFollLst.Count > 0 && wStaffFollwedRid > 0)
            //    SelectStaffFoll = StaffFollLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().Where(obj => obj.KeyID == wStaffFollwedRid).FirstOrDefault();
            if (__AllstaffFollLst != null && __AllstaffFollLst.Count > 0 && wStaffFollwedRid > 0)
                SelectStaffFoll = __AllstaffFollLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().Where(obj => obj.KeyID == wStaffFollwedRid).FirstOrDefault();
            wStaffTelephone = pStaffTelephone;
            wOwnerAuthTelephone = pOwnerAuthTelephone;
            wAssistantBookerPhn = pAssBookerTel;
            wDepositAmt = pDepositAmt;
            wDepositDebitDate = pDepositDebitDt ?? DateTime.Today;

            _oldStrValues.pDebitCounterRid = pDebitCounterRid;
            _oldStrValues.pReqCounterRid = pReqCounterRid;
            _oldStrValues.pReqAgentCodeIn = pReqAgentCodeIn;
            _oldStrValues.pDebitAgentCodeIn = pDebitAgentCodeIn;
            _oldStrValues.pAsstBooker = pAsstBooker;
            _oldStrValues.pAssBookerTel = pAssBookerTel;
            _oldStrValues.pReqCustomerRid = pReqCustomerRid;
            _oldStrValues.pReqDepartment = pReqDepartment;
            _oldStrValues.pReqUserRid = pReqUserRid;
            _oldStrValues.pDebitCustomerRid = pDebitCustomerRid;
            _oldStrValues.pApprovalAgentCodeIn = wOwnerCode;
            _oldStrValues.ComboText = ComboText;
            //_oldStrValues.pEventCodeRid = wEventCodeRid;

            _oldStrValues.pDeptFollwedCd = pDeptFollwedCd;
            _oldStrValues.pOwnerAuthTelephone = pOwnerAuthTelephone;
            _oldStrValues.pStaffFollwedRid = pStaffFollowRid;
            _oldStrValues.pStaffTelephone = pStaffTelephone;
            _oldStrValues.pAsstBookerEmail = pAsstBookerEmail;

            _oldStrValues.pDepositAmt = pDepositAmt;
            _oldStrValues.pDepositDebitDate = pDepositDebitDt;
            if (!string.IsNullOrEmpty(wDebitStrCounter))
                _oldStrValues.pDebitCounterRid = Convert.ToInt64(wDebitStrCounter);
            if (!string.IsNullOrEmpty(wReqStrCounter))
                _oldStrValues.pReqCounterRid = Convert.ToInt64(wReqStrCounter);
        }

        public void SetOwner() {
            GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp _rp = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt() { pAgentCodeIn = wOwnerCode, pwType = "", pwStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0 && _rp.wLst != null && _rp.wLst.Length > 0) {
                wOwnerName = _rp.wLst[0].wCName;
                cmbOwnerText = _rp.wLst[0].wCName;
            } else {
                wOwnerName = string.Empty;
                cmbOwnerText = string.Empty;
            }
        }

        public bool CheckChange() {
            if (CompareStringAndString(_oldStrValues.pApprovalAgentCodeIn, wOwnerCode) ||
                CompareStringAndString(_oldStrValues.pAssBookerTel, wAssistantBookerPhn) ||
                CompareStringAndString(_oldStrValues.pAsstBooker, wAssistantBooker) ||
                CompareStringAndString(_oldStrValues.pDebitAgentCodeIn, wDebitAccount) ||
                CompareStringAndString(_oldStrValues.pReqAgentCodeIn, wAccountRequested) ||
                CompareStringAndString(_oldStrValues.pReqDepartment, wDepartmentRequested) ||
                CompareStringAndString(_oldStrValues.ComboText, ComboText) ||
                CompareStringAndString(_oldStrValues.pDeptFollwedCd, wDeptFollwedCd) ||
                CompareStringAndString(_oldStrValues.pAsstBookerEmail, wAsstBookerEmail) ||
                CompareStringAndString(_oldStrValues.pOwnerAuthTelephone, wOwnerAuthTelephone) ||
                CompareStringAndString(_oldStrValues.pStaffTelephone, wStaffTelephone) ||
                CompareStringAndString(_oldStrValues.pDepositAmt.ToString(), wDepositAmt.ToString()) ||
                _oldStrValues.pStaffFollwedRid != wStaffFollwedRid ||
                _oldStrValues.pEventCodeRid != wEventCodeRid ||
                CompareLongAndString(_oldStrValues.pDebitCounterRid, string.IsNullOrEmpty(wDebitStrCounter) ? "-1" : wDebitStrCounter) ||
                CompareLongAndString(_oldStrValues.pDebitCustomerRid, wDebitClientAccount) ||
                CompareLongAndString(_oldStrValues.pReqCounterRid, wReqStrCounter) ||
                CompareLongAndString(_oldStrValues.pReqCustomerRid, wClientRequested) ||
                CompareLongAndString(_oldStrValues.pReqUserRid, wStaffRequested) ||
                _oldStrValues.pDepositDebitDate != wDepositDebitDate) {
                return true;
            } else {
                return false;
            }
        }

        public bool CompareStringAndString(string a, string b) {
            if (string.IsNullOrWhiteSpace(a) && string.IsNullOrWhiteSpace(b)) {
                return false;
            } else if (a != b) {
                return true;
            }
            return false;
        }

        public bool CompareLongAndString(long old, string sNew) {
            if (string.IsNullOrWhiteSpace(sNew)) {
                if (old != 0) {
                    return true;
                }
            } else if (old != Convert.ToInt64(sNew)) {
                return true;
            }
            return false;
        }

        public void SetOldObject() {
            _oldStrValues.pAssBookerTel = wAssistantBookerPhn;
            _oldStrValues.pAsstBooker = wAssistantBooker;
            _oldStrValues.pDebitAgentCodeIn = wDebitAccount;
            _oldStrValues.pReqAgentCodeIn = wAccountRequested;
            if (SelectedDepartment != null)
                _oldStrValues.pReqDepartment = SelectedDepartment.Key;
            _oldStrValues.ComboText = ComboText;
            _oldStrValues.pReqCustomerRid = string.IsNullOrWhiteSpace(wClientRequested) ? 0 : Convert.ToInt64(wClientRequested);
            _oldStrValues.pApprovalAgentCodeIn = wOwnerCode;
            if (!string.IsNullOrWhiteSpace(wDebitClientAccount))
                _oldStrValues.pDebitCustomerRid = Convert.ToInt64(wDebitClientAccount);
            if (SelectedRequestedStrCounter != null && !string.IsNullOrWhiteSpace(SelectedRequestedStrCounter.Key))
                _oldStrValues.pReqCounterRid = Convert.ToInt64(SelectedRequestedStrCounter.Key);
            if (SelectedDebitStrCounter != null && !string.IsNullOrWhiteSpace(SelectedDebitStrCounter.Key))
                _oldStrValues.pDebitCounterRid = Convert.ToInt64(SelectedDebitStrCounter.Key);
            if (!string.IsNullOrWhiteSpace(wStaffRequested))
                _oldStrValues.pReqUserRid = Convert.ToInt64(wStaffRequested);

            if (FollowUpDeptCd != null)
                _oldStrValues.pDeptFollwedCd = FollowUpDeptCd.Key;
            _oldStrValues.pOwnerAuthTelephone = wOwnerAuthTelephone;
            _oldStrValues.pStaffFollwedRid = wStaffFollwedRid;
            _oldStrValues.pStaffTelephone = wStaffTelephone;
            _oldStrValues.pAsstBookerEmail = wAsstBookerEmail;
            if (SelectedEventCode != null)
                _oldStrValues.pEventCodeRid = long.Parse(SelectedEventCode.Key);
            //_oldStrValues.pEventCodeRid = wEventCodeRid;
        }

        #endregion Event

        #region New fields

        private long __wStaffFollwedRid;

        public long wStaffFollwedRid {
            get { return this.__wStaffFollwedRid; }
            set {
                Set(() => wStaffFollwedRid, ref __wStaffFollwedRid, value);
                if (!IsInitState) {
                    var _q = StaffFollLst.Where(q => q.RowID == value);
                    if (_q.Any()) {
                        wStaffTelephone = _q.FirstOrDefault().wPrivateTel;
                    }
                }
            }
        }

        private GetUsers_ByDeptResult __selectedStaffFoll;

        public GetUsers_ByDeptResult SelectedStaffFoll {
            get { return this.__selectedStaffFoll; }
            set {
                Set(() => SelectedStaffFoll, ref __selectedStaffFoll, value);
                if (__selectedStaffFoll != null && IsEditMode) {
                    wStaffTelephone = __selectedStaffFoll.wPrivateTel;
                }
            }
        }

        private List<GetUsers_ByDeptResult> __AllstaffFollLst;
        private List<GetUsers_ByDeptResult> __staffFollLst;

        public List<GetUsers_ByDeptResult> StaffFollLst {
            get { return this.__staffFollLst; }
            set {
                Set(() => StaffFollLst, ref __staffFollLst, value);
                this.StaffFollProvide = new Provider.StaffSuggestionProvider(value?.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList());
            }
        }

        private void LoadStaffFollwed() {
            var tempStaffFollLst = Common.GetUsers_ByDept(wDeptFollwedCd, "ACTIVE", LoginInfo.wUsrSysLang); //__repository.GetUsers_ByDept(new GetUsers_ByDept_ShareRt { pDept = wDeptFollwedCd, pStatus = "ACTIVE", bLangCd = LoginInfo.wUsrSysLang });
            if (tempStaffFollLst != null && tempStaffFollLst.Count() > 0) {
                StaffFollLst = tempStaffFollLst;
            } else {
                StaffFollLst = new List<ShareService.GetUsers_ByDeptResult>();
                wStaffFollwedRid = -1;
            }
            var tempAllrp = Common.GetUsers_ByDept(wDeptFollwedCd, "", LoginInfo.wUsrSysLang); //__repository.GetUsers_ByDept(new GetUsers_ByDept_ShareRt { pDept = wDeptFollwedCd, pStatus = "", bLangCd = LoginInfo.wUsrSysLang });
            if (tempAllrp != null && tempAllrp.Count() > 0) {
                __AllstaffFollLst = tempAllrp;
            } else {
                __AllstaffFollLst = new List<ShareService.GetUsers_ByDeptResult>();
            }
        }

        private void LoadDeptStaffFollwed() {
            GetDeptFollowUser_ShareRp _rp = __repository.GetDeptFollowUsers(new GetDeptFollowUser_ShareRt { pAgentCodeIn = wAccountRequested });
            if (_rp.msg.Equals("OK") && _rp.wLst.Count() > 0) {
                GetDeptFollowUserResult _result = _rp.wLst[0];
                FollowUpDeptCd = DepartmentLst.Where(dl => dl.Key == _result.wDeptCode).FirstOrDefault();
                wStaffFollwedRid = _result.wUsrRid;
                if (__AllstaffFollLst?.Count > 0 && wStaffFollwedRid > 0)
                    SelectStaffFoll = __AllstaffFollLst.Select(item => new Option { Key = item.wCName, Title = item.wCName + item.Ename, KeyID = item.RowID }).FirstOrDefault(item => item.KeyID == wStaffFollwedRid);

            } else {
                FollowUpDeptCd = null;
                wStaffFollwedRid = 0;
                SelectStaffFoll = null;
                wStaffTelephone = string.Empty;
                //wAsstBookerEmail = string.Empty;
            }
        }

        private bool __isVisibleEBookingFields = true;

        public bool IsVisibleEBookingFields {
            get { return this.__isVisibleEBookingFields; }
            set {
                Set(() => IsVisibleEBookingFields, ref __isVisibleEBookingFields, value);
            }
        }

        private string __wAsstBookerEmail;

        public string wAsstBookerEmail {
            get { return this.__wAsstBookerEmail; }
            set {
                Set(() => wAsstBookerEmail, ref __wAsstBookerEmail, value);
            }
        }

        private string __wStaffTelephone;

        public string wStaffTelephone {
            get { return this.__wStaffTelephone; }
            set {
                //string _pattern = @"\+{1}([0-9]{1,3})-[0-9]*$\;?";
                //string _pattern1 = "^[0-9]*$";
                //if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern) && value.TakeWhile(c => c == '+').Count() == 1) {
                //    Set(() => wStaffTelephone, ref __wStaffTelephone, value);
                //} else if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern1)) {
                //    Utils.SetTelCountryCode(ref value);
                //    Set(() => wStaffTelephone, ref __wStaffTelephone, value);
                //} else {
                //    ShowMessage(DialogType.Warning, "Incorrect Phone format");
                Set(() => wStaffTelephone, ref __wStaffTelephone, value);
                //}
            }
        }

        private string __wOwnerAuthTelephone;

        public string wOwnerAuthTelephone {
            get { return this.__wOwnerAuthTelephone; }
            set {
                //string _pattern = @"\+{1}([0-9]{1,3})-[0-9]*$\;?";
                string _pattern1 = "^[0-9]*$";
                //if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern) && value.TakeWhile(c => c == '+').Count() == 1) {
                //    Set(() => wOwnerAuthTelephone, ref __wOwnerAuthTelephone, value);
                if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern1))
                    CRM.Share.Helper.Utils.SetTelCountryCode(ref value);

                Set(() => wOwnerAuthTelephone, ref __wOwnerAuthTelephone, value);
                //} else {
                //    ShowMessage(DialogType.Warning, "Incorrect Phone format");
                //    Set(() => wOwnerAuthTelephone, ref __wOwnerAuthTelephone, "");
                //}
            }
        }

        private string __wDeptFollwedCd;

        public string wDeptFollwedCd {
            get { return this.__wDeptFollwedCd; }
            set {
                Set(() => wDeptFollwedCd, ref __wDeptFollwedCd, value);
                LoadStaffFollwed();
            }
        }

        #endregion New fields
    }
}