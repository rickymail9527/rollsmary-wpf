using CRM.Share.Helper;
using CRM.Share.Model;
using CRM.Share.Provider;
using CRM.Share.Service;
using CRM.Share.ShareService;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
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

        #region PRIVATE FIELD
        private bool __isMDAgent; // MD轉介玩家戶口
        private bool __isMDFollow; // MD跟進戶口

        private Task __loadTask;
        private IShareRepository __repository;
        private List<GetAgentAuthListsResult> __tmpassistantBookerLst;
        private List<GetAgentAuthListsResult> __tmpClientRequestLst;
        private List<GetAgentAuthListsResult> __tmpDebitClientReqLst;
        private List<GetAgentAuthList_ByAgentCodeInResult> __tmpOwnerLst;
        private List<GetUsers_ByDeptResult> __tmpStaffReqLst;
        private List<GetUsers_ByDeptResult> __AllStaffReqLst;
        private List<GetUsers_ByDeptResult> __AllstaffFollLst;
        private UcStrCounterAndAccountModel _oldStrValues = new UcStrCounterAndAccountModel();
        #endregion

        #region PROPERTY
        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd) {
                        wAgentCodeText = Lang.wActReqForBooking,
                        wAgentCodeMinWidth = 160,
                        IsShowAgentRemark = false,
                        IncludeTerminate = "I",
                    };
                    __UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return __UcAgentVM;
            }
        }

        private UcAgentViewModel __UcAgentVM1;
        public UcAgentViewModel UcAgentVM1 {
            get {
                if (__UcAgentVM1 == null) {
                    __UcAgentVM1 = new UcAgentViewModel(this.FunctionCd) {
                        wAgentCodeText = Lang.wDebitAccount,
                        wAgentCodeMinWidth = 160,
                        IsShowAgentRemark = false,
                        IncludeTerminate = "I",
                    };
                    __UcAgentVM1.PropertyChanged += UcAgentVM1_PropertyChanged;
                }
                return __UcAgentVM1;
            }
        }

        // 旅遊套票需要用到時活動代碼
        private EventCodeSuggestionProvider __eventCodeSuggestionProvider;
        public EventCodeSuggestionProvider EventCodeSuggestionProvider {
            get { return __eventCodeSuggestionProvider ?? (__eventCodeSuggestionProvider = new EventCodeSuggestionProvider()); }
        }

        private bool __isVisible;
        public bool IsVisible {
            get { return __isVisible; }
            set { Set(() => IsVisible, ref __isVisible, value); }
        }

        private Option __selectedDepartment;
        public Option SelectedDepartment {
            get { return __selectedDepartment; }
            set {
                Set(() => SelectedDepartment, ref __selectedDepartment, value);
                wDepartmentRequested = value?.Key ?? string.Empty;
            }
        }

        private Option __followUpDeptCd;
        public Option FollowUpDeptCd {
            get { return __followUpDeptCd; }
            set {
                Set(() => FollowUpDeptCd, ref __followUpDeptCd, value);
                wDeptFollwedCd = value?.Key ?? string.Empty;
            }
        }

        private Option __selectedDebitStrCounter;
        public Option SelectedDebitStrCounter {
            get { return __selectedDebitStrCounter; }
            set {
                Set(() => SelectedDebitStrCounter, ref __selectedDebitStrCounter, value);
                wDebitStrCounter = value?.Key ?? string.Empty;
            }
        }

        private Option __selectedRequestedStrCounter;
        public Option SelectedRequestedStrCounter {
            get { return __selectedRequestedStrCounter; }
            set {
                Set(() => SelectedRequestedStrCounter, ref __selectedRequestedStrCounter, value);
                wReqStrCounter = value?.Key ?? string.Empty;
            }
        }

        private string __comboText;
        public string ComboText {
            get { return __comboText; }
            set {
                Set(() => ComboText, ref __comboText, value);
                IsDirty = true;
                if (__tmpassistantBookerLst != null) {
                    if (!string.IsNullOrEmpty(value)) {
                        AssistantBookerLst = new ObservableCollection<GetAgentAuthListsResult>(__tmpassistantBookerLst.Where(item => item.wCName.ToLower().IndexOf(value.ToLower()) >= 0));
                    } else {
                        AssistantBookerLst = new ObservableCollection<GetAgentAuthListsResult>(__tmpassistantBookerLst);
                        wAssistantBookerPhn = string.Empty;
                    }

                }
            }
        }

        private string __cmbClientText;
        public string cmbClientText {
            get { return __cmbClientText; }
            set {
                Set(() => cmbClientText, ref __cmbClientText, value);
                if (__tmpClientRequestLst != null) {
                    if (!string.IsNullOrEmpty(value))
                        ClientRequestLst = new ObservableCollection<GetAgentAuthListsResult>(__tmpClientRequestLst.Where(item => item.wCName.ToLower().IndexOf(value.ToLower()) >= 0));
                    else
                        ClientRequestLst = new ObservableCollection<GetAgentAuthListsResult>(__tmpClientRequestLst.ToList());
                }
            }
        }

        private string __cmbDebitClientText;
        public string cmbDebitClientText {
            get { return __cmbDebitClientText; }
            set {
                Set(() => cmbDebitClientText, ref __cmbDebitClientText, value);
                if (__tmpDebitClientReqLst != null) {
                    if (!string.IsNullOrEmpty(value))
                        DebitClientReqLst = new ObservableCollection<GetAgentAuthListsResult>(__tmpDebitClientReqLst.Where(item => item.wCName.ToLower().IndexOf(value.ToLower()) >= 0));
                    else
                        DebitClientReqLst = new ObservableCollection<GetAgentAuthListsResult>(__tmpDebitClientReqLst.ToList());
                }
            }
        }

        private string __cmbOwnerText;
        public string cmbOwnerText {
            get { return __cmbOwnerText; }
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
            get { return __cmbStaffReqText; }
            set {
                if (__cmbStaffReqText == value)
                    return;

                Set(() => cmbStaffReqText, ref __cmbStaffReqText, value);
                if (__tmpStaffReqLst != null) {
                    if (!string.IsNullOrEmpty(value))
                        StaffReqLst = __tmpStaffReqLst.Where(item => item.wCName.ToLower().Contains(value.ToLower())).ToList();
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
            get { return __staffReqName; }
            set { Set(() => StaffReqName, ref __staffReqName, value); }
        }

        private string __staffFollName;
        public string StaffFollName {
            get { return __staffFollName; }
            set { Set(() => StaffFollName, ref __staffFollName, value); }
        }

        private string __departmentName;
        public string DepartmentName {
            get { return __departmentName; }
            set { Set(() => DepartmentName, ref __departmentName, value); }
        }

        private string __followUpDeptName;
        public string FollowUpDeptName {
            get { return __followUpDeptName; }
            set { Set(() => FollowUpDeptName, ref __followUpDeptName, value); }
        }

        private string __debitStrCounterName;
        public string DebitStrCounterName {
            get { return __debitStrCounterName; }
            set { Set(() => DebitStrCounterName, ref __debitStrCounterName, value); }
        }

        private string __requestedStrCounterName;
        public string RequestedStrCounterName {
            get { return __requestedStrCounterName; }
            set { Set(() => RequestedStrCounterName, ref __requestedStrCounterName, value); }
        }

        private bool __isEnableDepositAmt = true;
        public bool IsEnableDepositAmt {
            get { return __isEnableDepositAmt; }
            set { Set(() => IsEnableDepositAmt, ref __isEnableDepositAmt, value); }
        }

        private bool __isShowDepositAmt = true;
        public bool IsShowDepositAmt {
            get { return __isShowDepositAmt; }
            set { Set(() => IsShowDepositAmt, ref __isShowDepositAmt, value); }
        }

        private bool __isVisibleDebitSerCounter = true;
        public bool IsVisibleDebitSerCounter {
            get { return __isVisibleDebitSerCounter; }
            set { Set(() => IsVisibleDebitSerCounter, ref __isVisibleDebitSerCounter, value); }
        }

        private bool __isAutoCompleteCoordinator = false;
        public bool IsAutoCompleteCoordinator {
            get { return __isAutoCompleteCoordinator; }
            set { Set(() => IsAutoCompleteCoordinator, ref __isAutoCompleteCoordinator, value); }
        }

        private decimal __wDepositAmt;
        public decimal wDepositAmt {
            get { return __wDepositAmt; }
            set { Set(() => wDepositAmt, ref __wDepositAmt, value); }
        }

        private DateTime? __wDepositDebitDate = DateTime.Now.Date;
        public DateTime? wDepositDebitDate {
            get { return (__wDepositDebitDate == DateTime.MinValue ? default(DateTime?) : __wDepositDebitDate) ?? (__wDepositDebitDate = DateTime.Today); }
            set { Set(() => wDepositDebitDate, ref __wDepositDebitDate, value); }
        }

        private string __staffFollwedText;
        public string StaffFollwedText {
            get { return __staffFollwedText; }
            set {
                Set(() => StaffFollwedText, ref __staffFollwedText, value);
                if (!IsInitState) {
                    if (__staffFollwedText != null && (PageActionType == ActionType.INSERT || PageActionType == ActionType.EDIT) && StaffFollLst != null) {
                        if (StaffFollLst.Any(obj => obj.wCName == __staffFollwedText)) {
                            wStaffTelephone = StaffFollLst.FirstOrDefault(item => item.wCName == __staffFollwedText)?.wPrivateTel;
                        }
                    }
                }
            }
        }

        private string __eventCodeText;
        public string EventCodeText {
            get { return __eventCodeText; }
            set { Set(() => EventCodeText, ref __eventCodeText, value); }
        }

        private string __staffReqID;
        public string StaffReqID {
            get { return __staffReqID; }
            set { Set(() => StaffReqID, ref __staffReqID, value); }
        }

        private bool _IsTelMask = true;
        public bool IsTelMask {
            get { return _IsTelMask; }
            set { Set(() => IsTelMask, ref _IsTelMask, value); }
        }

        private StaffSuggestionProvider __staffReqLstProvide;
        public StaffSuggestionProvider StaffReqLstProvide {
            get { return __staffReqLstProvide; }
            set { Set(() => StaffReqLstProvide, ref __staffReqLstProvide, value); }
        }

        private Option __selectedStaffReq;
        public Option SelectedStaffReq {
            get { return __selectedStaffReq; }
            set {
                Set(() => SelectedStaffReq, ref __selectedStaffReq, value);
                if (__selectedStaffReq != null) {
                    wStaffRequestedName = __selectedStaffReq.Key;
                    wStaffRequested = __selectedStaffReq.KeyID.ToString();
                    if (!string.IsNullOrEmpty(wStaffRequested) && __tmpStaffReqLst != null && !IsEditMode) {
                        if (__tmpStaffReqLst.Any(item => item.RowID == __selectedStaffReq.KeyID)) {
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
                wStaffRequestedName = value?.Key ?? string.Empty;
                cmbStaffReqText = value?.Key ?? string.Empty;
                wStaffRequested = value?.KeyID.ToString() ?? "0";

                StaffReqID = value?.Key != null ? value.wDescr : string.Empty;

                //OP#32969，自動填入要求客人
                if (!this.IsInitState && this.IsAutoCompleteCoordinator && this.SelectedDepartment.Key != "ROOM") {
                    this.wCoordinator = (value?.Title).IsNull(wCoordinator);
                }

                // OP#25327 Booking SMS 抬頭優化
                if (!this.IsInitState && !this.__isMDAgent && this.__isMDFollow && (wDepartmentRequested == "DEVELOP" || wDepartmentRequested == "HOUSEKEEPER" || wDepartmentRequested == "FRONT"))
                    this.wCoordinator = (value?.Title).IsNull(wCoordinator);
            }
        }


        private StaffSuggestionProvider __staffFollstProvide;
        public StaffSuggestionProvider StaffFollProvide {
            get { return __staffFollstProvide; }
            set { Set(() => StaffFollProvide, ref __staffFollstProvide, value); }
        }

        private Option __selectStaffFoll;
        public Option SelectStaffFoll {
            get { return __selectStaffFoll; }
            set {
                Set(() => SelectStaffFoll, ref __selectStaffFoll, value);
                wStaffFollwedRid = value != null ? Convert.ToInt64(value.KeyID) : 0;
                StaffFollwedText = value != null ? value.Key : string.Empty;

                // OP#25327 Booking SMS 抬頭優化
                if (!this.IsInitState && this.__isMDAgent)
                    wCoordinator = (value?.Title).IsNull(wCoordinator);
            }
        }

        private ObservableCollection<Option> __serviceCountLst;
        public ObservableCollection<Option> ServiceCountLst {
            get { return __serviceCountLst; }
            set { Set(() => ServiceCountLst, ref __serviceCountLst, value); }
        }

        private ObservableCollection<Option> __debitAccountLst;
        public ObservableCollection<Option> DebitAccountLst {
            get { return __debitAccountLst; }
            set { Set(() => DebitAccountLst, ref __debitAccountLst, value); }
        }

        private ObservableCollection<Option> __agentLst;
        public ObservableCollection<Option> AgentLst {
            get { return __agentLst; }
            set { Set(() => AgentLst, ref __agentLst, value); }
        }

        private ObservableCollection<GetAgentAuthListsResult> __assistantBookerLst;
        public ObservableCollection<GetAgentAuthListsResult> AssistantBookerLst {
            get { return __assistantBookerLst; }
            set { Set(() => AssistantBookerLst, ref __assistantBookerLst, value); }
        }

        private ObservableCollection<GetAgentAuthListsResult> __clientRequestLst;
        public ObservableCollection<GetAgentAuthListsResult> ClientRequestLst {
            get { return __clientRequestLst; }
            set { Set(() => ClientRequestLst, ref __clientRequestLst, value); }
        }

        private ObservableCollection<GetAgentAuthListsResult> __debitClientReqLst;
        public ObservableCollection<GetAgentAuthListsResult> DebitClientReqLst {
            get { return __debitClientReqLst; }
            set { Set(() => DebitClientReqLst, ref __debitClientReqLst, value); }
        }

        private ObservableCollection<GetAgentAuthList_ByAgentCodeInResult> __ownerLst;
        public ObservableCollection<GetAgentAuthList_ByAgentCodeInResult> OwnerLst {
            get { return __ownerLst; }
            set { Set(() => OwnerLst, ref __ownerLst, value); }
        }

        private List<GetUsers_ByDeptResult> __staffReqLst;
        public List<GetUsers_ByDeptResult> StaffReqLst {
            get { return __staffReqLst; }
            set {
                Set(() => StaffReqLst, ref __staffReqLst, value);
                this.StaffReqLstProvide = new StaffSuggestionProvider(value?.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID, wDescr = lst.wUsrId }));
                if (StaffReqLst != null)
                    System.Diagnostics.Debug.WriteLine("####StaffReqLst" + StaffReqLst.Count().ToString() + cmbStaffReqText);
            }
        }

        private GetAgentAuthListsResult __selectedAssistantBooker;
        public GetAgentAuthListsResult SelectedAssistantBooker {
            get { return __selectedAssistantBooker; }
            set {
                // 初始化時，不執行自動關聯
                if (Set(() => SelectedAssistantBooker, ref __selectedAssistantBooker, value) && !this.IsInitState) {
                    if (__selectedAssistantBooker != null) {
                        wAssistantBooker = __selectedAssistantBooker.wCName;
                        wAssistantBookerId = __selectedAssistantBooker.wAgentCodeIn;
                        if (!string.IsNullOrEmpty(wAssistantBookerId)) {
                            var agentAuthListDtl = __repository.GetAgentAuthListDtl_ByAgentCodeIn(new GetAgentAuthListDtl_ByAgentCodeIn_ShareRt { pAgentCodeIn = wAssistantBookerId, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                            if (agentAuthListDtl.msg.Equals("OK") && agentAuthListDtl.wRecordCount > 0) {
                                wAssistantBookerPhn = agentAuthListDtl.wLst[0].wTel;
                            }
                        }
                    } else {
                        wAssistantBookerPhn = string.Empty;
                    }
                }

            }
        }

        private GetAgentAuthListsResult __selectedClientRequest;
        public GetAgentAuthListsResult SelectedClientRequest {
            get { return __selectedClientRequest; }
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
            get { return __selectedDebitClientRequest; }
            set {
                Set(() => SelectedDebitClientRequest, ref __selectedDebitClientRequest, value);
                if (__selectedDebitClientRequest != null) {
                    wDebitClientAccountName = __selectedDebitClientRequest.wCName;
                    wDebitClientAccount = __selectedDebitClientRequest.wAgentCodeIn;
                }
            }
        }

        private bool __isEditMode;
        public bool IsEditMode {
            get { return __isEditMode; }
            set { Set(() => IsEditMode, ref __isEditMode, value); }
        }

        private GetUsers_ByDeptResult __selectedStaffRequested;
        public GetUsers_ByDeptResult SelectedStaffRequested {
            get { return __selectedStaffRequested; }
            set {
                Set(() => SelectedStaffRequested, ref __selectedStaffRequested, value);
                if (__selectedStaffRequested != null) {
                    wStaffRequestedName = __selectedStaffRequested.wCName;
                    wStaffRequested = __selectedStaffRequested.RowID.ToString();
                    if (!string.IsNullOrEmpty(wStaffRequested) && __tmpStaffReqLst != null && !IsEditMode) {
                        if (__tmpStaffReqLst.Any(item => item.RowID == __selectedStaffRequested.RowID)) {
                            var usr = __tmpStaffReqLst.FirstOrDefault(item => item.RowID == __selectedStaffRequested.RowID);
                            wAssistantBooker = usr.wCName;
                            wAssistantBookerPhn = string.IsNullOrWhiteSpace(usr.wPrivateTel) ? string.Empty : usr.wPrivateTel;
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
            get { return __departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        private ObservableCollection<Option> __debitClientAccountLst;
        public ObservableCollection<Option> DebitClientAccountLst {
            get { return __debitClientAccountLst; }
            set { Set(() => DebitClientAccountLst, ref __debitClientAccountLst, value); }
        }

        private ObservableCollection<Option> __staffLst;
        public ObservableCollection<Option> StaffLst {
            get { return __staffLst; }
            set { Set(() => StaffLst, ref __staffLst, value); }
        }

        public IEnumerable<Option> EventCodeLst {
            get { return this.EventCodeSuggestionProvider.EventCodeLst; }
        }

        private Option __selectedEventCode;
        public Option SelectedEventCode {
            get { return __selectedEventCode; }
            set {
                Set(() => SelectedEventCode, ref __selectedEventCode, value);
                if (value != null) {
                    wEventCodeRid = long.Parse(value.Key);
                }
            }
        }

        private long __wEventCodeRid;
        public long wEventCodeRid {
            get { return __wEventCodeRid; }
            set {
                if (Set(() => wEventCodeRid, ref __wEventCodeRid, value)) {
                    this.SelectedEventCode = this.EventCodeAllList?.Where(item => item.RowID == this.wEventCodeRid).Select(item => new Option { Title = item.wEventCode + " - " + item.Name, Key = item.RowID.ToString() }).FirstOrDefault();
                }
            }
        }

        private string __wDebitStrCounter;
        public string wDebitStrCounter {
            get { return __wDebitStrCounter; }
            set { Set(() => wDebitStrCounter, ref __wDebitStrCounter, value); }
        }

        private string __wReqStrCounter;
        public string wReqStrCounter {
            get { return __wReqStrCounter; }
            set { Set(() => wReqStrCounter, ref __wReqStrCounter, value); }
        }

        private string __wAccountRequested;
        public string wAccountRequested {
            get { return __wAccountRequested; }
            set { Set(() => wAccountRequested, ref __wAccountRequested, value); }
        }

        private string __wDebitAccount;
        public string wDebitAccount {
            get { return __wDebitAccount; }
            set { Set(() => wDebitAccount, ref __wDebitAccount, value); }
        }

        private string __wDebitAccountName;
        public string wDebitAccountName {
            get { return __wDebitAccountName; }
            set { Set(() => wDebitAccountName, ref __wDebitAccountName, value); }
        }

        private string __wAssistantBooker;
        public string wAssistantBooker {
            get { return __wAssistantBooker; }
            set { Set(() => wAssistantBooker, ref __wAssistantBooker, value); }
        }

        private string __wAssistantBookerId;
        public string wAssistantBookerId {
            get { return __wAssistantBookerId; }
            set { Set(() => wAssistantBookerId, ref __wAssistantBookerId, value); }
        }

        private string __wAssistantBookerPhn;
        public string wAssistantBookerPhn {
            get { return __wAssistantBookerPhn; }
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
            get { return __wClientRequested; }
            set { Set(() => wClientRequested, ref __wClientRequested, value); }
        }

        private string __wClientRequestedName;
        public string wClientRequestedName {
            get { return __wClientRequestedName; }
            set { Set(() => wClientRequestedName, ref __wClientRequestedName, value); }
        }

        private string __wDebitClientAccount;
        public string wDebitClientAccount {
            get { return __wDebitClientAccount; }
            set { Set(() => wDebitClientAccount, ref __wDebitClientAccount, value); }
        }

        private string __wDebitClientAccountName;
        public string wDebitClientAccountName {
            get { return __wDebitClientAccountName; }
            set { Set(() => wDebitClientAccountName, ref __wDebitClientAccountName, value); }
        }

        private string __wOwnerCode;
        public string wOwnerCode {
            get { return string.IsNullOrWhiteSpace(__wOwnerCode) ? string.Empty : __wOwnerCode; }
            set { Set(() => wOwnerCode, ref __wOwnerCode, value); }
        }

        private string __wOwnerName;
        public string wOwnerName {
            get { return __wOwnerName; }
            set {
                Set(() => wOwnerName, ref __wOwnerName, value);
                if (!string.IsNullOrEmpty(value) && OwnerLst != null && !IsInitState) {
                    var _owners = OwnerLst.Where(item => item.wCName == value);
                    if (_owners.Any()) {
                        wOwnerCode = _owners.FirstOrDefault().wAgentCodeIn;
                        wOwnerAuthTelephone = _owners.FirstOrDefault().wTel;
                    }
                }

                if (string.IsNullOrEmpty(value)) {
                    wOwnerAuthTelephone = "";
                }
            }
        }

        private string __wStaffRequested;
        public string wStaffRequested {
            get { return __wStaffRequested; }
            set { Set(() => wStaffRequested, ref __wStaffRequested, value); }
        }

        private string __wStaffRequestedName;
        public string wStaffRequestedName {
            get { return __wStaffRequestedName; }
            set { Set(() => wStaffRequestedName, ref __wStaffRequestedName, value); }
        }

        private string __wDepartmentRequested;
        public string wDepartmentRequested {
            get { return __wDepartmentRequested; }
            set {
                if (__wDepartmentRequested == value)
                    return;

                Set(() => wDepartmentRequested, ref __wDepartmentRequested, value);
                if (!IsUpdate) {
                    if (!string.IsNullOrEmpty(__wDepartmentRequested)) {
                        var temp = CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(__wDepartmentRequested, "ACTIVE", LoginInfo.wUsrSysLang);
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
                    var tempMUsersLists = CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(__wDepartmentRequested, "ACTIVE", LoginInfo.wUsrSysLang);
                    if (tempMUsersLists != null && tempMUsersLists.Count() > 0) {
                        StaffReqLst = tempMUsersLists;
                        __tmpStaffReqLst = StaffReqLst.Select(s => s).ToList();
                    }
                    var tempAllUsersLists = CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(__wDepartmentRequested, "", LoginInfo.wUsrSysLang);
                    if (tempAllUsersLists != null && tempAllUsersLists.Count() > 0) {
                        __AllStaffReqLst = tempAllUsersLists;
                    }
                }
            }
        }

        private bool __isEnableActReqDetail;
        public bool IsEnableActReqDetail {
            get { return __isEnableActReqDetail; }
            set { Set(() => IsEnableActReqDetail, ref __isEnableActReqDetail, value); }
        }

        private bool __isEnableClientReqDetail;
        public bool IsEnableClientReqDetail {
            get { return __isEnableClientReqDetail; }
            set { Set(() => IsEnableClientReqDetail, ref __isEnableClientReqDetail, value); }
        }

        private GetAgentAuthList_AgentCode_ShareRp __accountRequestAgentLst;
        public GetAgentAuthList_AgentCode_ShareRp AccountRequestAgentLst {
            get { return __accountRequestAgentLst; }
            set { Set(() => AccountRequestAgentLst, ref __accountRequestAgentLst, value); }
        }

        private GetAgentAuthList_AgentCode_ShareRp __debitAccountRequestLst;
        public GetAgentAuthList_AgentCode_ShareRp DebitAccountRequestLst {
            get { return __debitAccountRequestLst; }
            set { Set(() => DebitAccountRequestLst, ref __debitAccountRequestLst, value); }
        }

        private GetAgentAuthLists_ShareRp __agentAuthLists;
        public GetAgentAuthLists_ShareRp AgentAuthLists {
            get { return __agentAuthLists; }
            set { Set(() => AgentAuthLists, ref __agentAuthLists, value); }
        }

        private GetUsers_ByDept_ShareRp __mUsersLists;
        public GetUsers_ByDept_ShareRp MUsersLists {
            get { return __mUsersLists; }
            set { Set(() => MUsersLists, ref __mUsersLists, value); }
        }

        private bool __isEnable = true;
        public bool IsEnable {
            get { return __isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
        }

        private bool __isUpdate;
        public bool IsUpdate {
            get { return __isUpdate; }
            set { Set(() => IsUpdate, ref __isUpdate, value); }
        }

        private bool __isDebitServiceCounterEnable = true;
        public bool IsDebitServiceCounterEnable {
            get { return __isDebitServiceCounterEnable; }
            set { Set(() => IsDebitServiceCounterEnable, ref __isDebitServiceCounterEnable, value); }
        }

        private bool __isReqServiceCounterEnable = true;
        public bool IsReqServiceCounterEnable {
            get { return __isReqServiceCounterEnable; }
            set { Set(() => IsReqServiceCounterEnable, ref __isReqServiceCounterEnable, value); }
        }

        private bool __isAccReqEnable = true;
        public bool IsAccReqEnable {
            get { return __isAccReqEnable; }
            set { Set(() => IsAccReqEnable, ref __isAccReqEnable, value); }
        }

        private bool __isAsstBookerEnable;
        public bool IsAsstBookerEnable {
            get { return __isAsstBookerEnable; }
            set { Set(() => IsAsstBookerEnable, ref __isAsstBookerEnable, value); }
        }

        private bool __isAsstBookerPhoneEnable;
        public bool IsAsstBookerPhoneEnable {
            get { return __isAsstBookerPhoneEnable; }
            set { Set(() => IsAsstBookerPhoneEnable, ref __isAsstBookerPhoneEnable, value); }
        }

        private bool __isClientReqEnable;
        public bool IsClientReqEnable {
            get { return __isClientReqEnable; }
            set { Set(() => IsClientReqEnable, ref __isClientReqEnable, value); }
        }

        private bool __isDebitClientEnable;
        public bool IsDebitClientEnable {
            get { return __isDebitClientEnable; }
            set { Set(() => IsDebitClientEnable, ref __isDebitClientEnable, value); }
        }

        private bool __isOwnerEnable;
        public bool IsOwnerEnable {
            get { return __isOwnerEnable; }
            set { Set(() => IsOwnerEnable, ref __isOwnerEnable, value); }
        }

        private bool __isDeptReqEnable = true;
        public bool IsDeptReqEnable {
            get { return __isDeptReqEnable; }
            set { Set(() => IsDeptReqEnable, ref __isDeptReqEnable, value); }
        }

        private bool __isStaffReqEnable = true;
        public bool IsStaffReqEnable {
            get { return __isStaffReqEnable; }
            set { Set(() => IsStaffReqEnable, ref __isStaffReqEnable, value); }
        }

        private bool __isDebitAgentEnabled;
        public bool IsDebitAgentEnabled {
            get { return __isDebitAgentEnabled; }
            set { Set(() => IsDebitAgentEnabled, ref __isDebitAgentEnabled, value); }
        }
        private bool __isUser;
        public bool IsUser {
            get { return __isUser; }
            set {
                Set(() => IsUser, ref __isUser, value);
                if (!string.IsNullOrEmpty(wCoordinator) && value) {
                    wUser = wCoordinator;
                }
            }
        }

        private Visibility __isVisibleDebitAccount;
        public Visibility IsVisibleDebitAccount {
            get { return __isVisibleDebitAccount; }
            set { Set(() => IsVisibleDebitAccount, ref __isVisibleDebitAccount, value); }
        }

        private bool __isOwnerShow = false;
        public bool IsOwnerShow {
            get { return __isOwnerShow; }
            set { Set(() => IsOwnerShow, ref __isOwnerShow, value); }
        }


        private bool __isVisibleEventCode;
        public bool IsVisibleEventCode {
            get { return __isVisibleEventCode; }
            set {
                Set(() => IsVisibleEventCode, ref __isVisibleEventCode, value);
                LoadEventCode();
            }
        }

        private long __wStaffFollwedRid;

        public long wStaffFollwedRid {
            get { return __wStaffFollwedRid; }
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
            get { return __selectedStaffFoll; }
            set {
                Set(() => SelectedStaffFoll, ref __selectedStaffFoll, value);
                if (__selectedStaffFoll != null && IsEditMode) {
                    wStaffTelephone = __selectedStaffFoll.wPrivateTel;
                }
            }
        }

        private List<GetUsers_ByDeptResult> __staffFollLst;
        public List<GetUsers_ByDeptResult> StaffFollLst {
            get { return __staffFollLst; }
            set {
                Set(() => StaffFollLst, ref __staffFollLst, value);
                this.StaffFollProvide = new StaffSuggestionProvider(value?.Select(item => new Option { Key = item.wCName, Title = item.wCName + (item.wCName != item.Ename ? item.Ename : string.Empty), KeyID = item.RowID }));
            }
        }

        private bool __isVisibleEBookingFields = true;
        public bool IsVisibleEBookingFields {
            get { return __isVisibleEBookingFields; }
            set { Set(() => IsVisibleEBookingFields, ref __isVisibleEBookingFields, value); }
        }

        private string __wAsstBookerEmail;
        public string wAsstBookerEmail {
            get { return __wAsstBookerEmail; }
            set { Set(() => wAsstBookerEmail, ref __wAsstBookerEmail, value); }
        }

        private string __wStaffTelephone;
        public string wStaffTelephone {
            get { return __wStaffTelephone; }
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
            get { return __wOwnerAuthTelephone; }
            set {
                //string _pattern = @"\+{1}([0-9]{1,3})-[0-9]*$\;?";
                string _pattern1 = "^[0-9]*$";
                //if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern) && value.TakeWhile(c => c == '+').Count() == 1) {
                //    Set(() => wOwnerAuthTelephone, ref __wOwnerAuthTelephone, value);
                if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern1))
                    Utils.SetTelCountryCode(ref value);

                Set(() => wOwnerAuthTelephone, ref __wOwnerAuthTelephone, value);

                IsTelMask = true;
                //} else {
                //    ShowMessage(DialogType.Warning, "Incorrect Phone format");
                //    Set(() => wOwnerAuthTelephone, ref __wOwnerAuthTelephone, "");
                //}
            }
        }

        private string __wDeptFollwedCd;
        public string wDeptFollwedCd {
            get { return __wDeptFollwedCd; }
            set {
                Set(() => wDeptFollwedCd, ref __wDeptFollwedCd, value);
                LoadStaffFollwed();
            }
        }

        private string __wCoordinator;
        public string wCoordinator {
            get { return __wCoordinator; }
            set {
                Set(() => wCoordinator, ref __wCoordinator, value);
                if (IsUser) {
                    wUser = wCoordinator;
                }
            }
        }

        private string __wUser;
        public string wUser {
            get { return __wUser; }
            set {
                Set(() => wUser, ref __wUser, value);
            }
        }

        private GetServiceCounterResult[] __serviceCounterAllList;
        public GetServiceCounterResult[] ServiceCounterAllList {
            get { return __serviceCounterAllList; }
            set { Set(() => ServiceCounterAllList, ref __serviceCounterAllList, value); }
        }

        private GetEventCodeListResult[] __eventCodeAllList;
        public GetEventCodeListResult[] EventCodeAllList {
            get { return __eventCodeAllList; }
            set { Set(() => EventCodeAllList, ref __eventCodeAllList, value); }
        }

        #endregion

        #region INPUT COMMANDS
        private ICommand __searchDebitAccountCommand;
        public ICommand SearchDebitAccountCommand {
            get { return __searchDebitAccountCommand ?? (__searchDebitAccountCommand = new RelayCommand(() => SearchDebitAccountInfo())); }
        }

        private ICommand __searchAssistantBrokerCommand;
        public ICommand SearchAssistantBrokerCommand {
            get { return __searchAssistantBrokerCommand ?? (__searchAssistantBrokerCommand = new RelayCommand(() => SearchAssistantBrokerInfo())); }
        }

        private ICommand __SearchDebitClientAccountCommand;
        public ICommand SearchDebitClientAccountCommand {
            get { return __SearchDebitClientAccountCommand ?? (__SearchDebitClientAccountCommand = new RelayCommand(() => SearchDebitClientAccountInfo())); }
        }

        private ICommand __SearchStaffRequestedCommand;
        public ICommand SearchStaffRequestedCommand {
            get { return __SearchStaffRequestedCommand ?? (__SearchStaffRequestedCommand = new RelayCommand(() => SearchStaffRequestedInfo())); }
        }

        private ICommand __SwitchDepositAmtCommand;
        public ICommand SwitchDepositAmtCommand {
            get { return __SwitchDepositAmtCommand ?? (__SwitchDepositAmtCommand = new RelayCommand(() => IsEnableDepositAmt = !IsEnableDepositAmt)); }
        }

        private ICommand __getStaffRequestedCommand;
        public ICommand GetStaffRequestedCommand {
            get { return __getStaffRequestedCommand ?? (__getStaffRequestedCommand = new RelayCommand<object>((param) => OnGetStaffRequestedCommand((param as string)))); }
        }

        private ICommand __getOwnerCommand;
        public ICommand GetOwnerCommand {
            get { return __getOwnerCommand ?? (__getOwnerCommand = new RelayCommand<object>((param) => OnGetOwnerCommand())); }
        }

        private ICommand __getClientRequestedCommand;
        public ICommand GetClientRequestedCommand {
            get { return __getClientRequestedCommand ?? (__getClientRequestedCommand = new RelayCommand<object>((param) => OnGetClientRequestedCommand((param as string)))); }
        }

        private ICommand __getDebitClientRequestedCommand;
        public ICommand GetDebitClientRequestedCommand {
            get { return __getDebitClientRequestedCommand ?? (__getDebitClientRequestedCommand = new RelayCommand<object>((param) => OnGetDebitClientRequestedCommand((param as string)))); }
        }

        private ICommand __cleanAssistantBookerPhnCommand;
        public ICommand CleanAssistantBookerPhnCommand {
            get { return __cleanAssistantBookerPhnCommand ?? (__cleanAssistantBookerPhnCommand = new RelayCommand<object>((param) => OnCleanAssistantBookerPhnCommand())); }
        }

        private ICommand _ShowTelCommand;
        public ICommand ShowTelCommand {
            get {
                if (_ShowTelCommand == null) {
                    _ShowTelCommand = new RelayCommand<object>((param) => OnShowTel());
                }
                return _ShowTelCommand;
            }
        }

        #endregion

        public UcStrCounterAndAccountViewModel(Visibility isVisibleDebitAccount, bool isUpdate, bool isDebitAgentEnabled) {
            __repository = new ShareRepository();

            IsUpdate = isUpdate;
            IsDebitAgentEnabled = isDebitAgentEnabled;
            IsVisibleDebitAccount = isVisibleDebitAccount;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "CRM_SETTINGS";
            ModuleTitle = "Uc Service Counter And Account";

            LoadData(IsUpdate);
        }


        #region Function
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

        public void OnGetOwnerCommand() {
            if (!string.IsNullOrWhiteSpace(cmbOwnerText) && OwnerLst != null && OwnerLst.Count > 0) {
                if (OwnerLst.Count(item => item.wCName.ToLower() == cmbOwnerText.ToLower()) == 0) {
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

        public void OnCleanAssistantBookerPhnCommand() {
            wAssistantBookerPhn = string.Empty;
        }

        private async void SearchDebitAccountInfo() {
            var result = await this.GetAgentAuthByCName(wDebitAccountName);
            if (result != null) {
                wDebitAccount = result.wAgentCodeIn;
            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgInvalidDebitAccount);
            }
        }

        private async void SearchAssistantBrokerInfo() {
            var result = await this.GetAgentAuthByCName(wAssistantBooker);
            if (result != null) {
                wAssistantBooker = result.wCName;
                wAssistantBookerPhn = result.wTel;
            } else {
                wAssistantBookerPhn = string.Empty;
                ShowMessage(DialogType.Caution, Lang.global_msgInvalidAssistantBroker);
            }
        }

        private async void SearchDebitClientAccountInfo() {
            var result = await this.GetAgentAuthByCName(wDebitClientAccountName);
            if (result != null) {
                wDebitClientAccount = result.wAgentCodeIn;
            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgInvalidDebitClientRequested);
            }
        }

        private async void SearchStaffRequestedInfo() {
            var result = await this.GetAgentAuthByCName(wStaffRequestedName);
            if (result != null) {
                wStaffRequested = result.wAgentCodeIn;
            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgInvalidStaffRequested);
            }
        }

        private Task<GetAgentAuthList_ByCNameResult> GetAgentAuthByCName(string pCName) {
            return Task.Factory.StartNew(() => {
                var _rt = new GetAgentAuthList_ByCName_ShareRt() {
                    pCName = pCName,
                    pType = "Auth",
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = __repository.GetAgentAuthList_ByCName(_rt);

                return _rp?.wLst?.FirstOrDefault();
            });
        }

        private async void LoadEventCode() {
            if (this.EventCodeLst?.Any() != true)
                await Task.Factory.StartNew(() => this.EventCodeSuggestionProvider.LoadData());

            this.SelectedEventCode = this.EventCodeAllList?.Where(item => item.RowID == this.wEventCodeRid).Select(item => new Option { Title = item.wEventCode + " - " + item.Name, Key = item.RowID.ToString() }).FirstOrDefault();

        }

        public void LoadData(bool isUpdate) {
            try {

                // 每次只能有一個線程在LoadData，否則可能會產生線程衝突
                this.__loadTask?.Wait();
                this.__loadTask = Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => this.LoadServiceCounter(),
                        () => this.LoadDepartment(),
                        () => this.LoadStaffFollwed(),
                        () => this.LoadServiceCounterAllList(),
                        () => this.LoadEvenCodeAllList(),
                        () => {
                            if (!isUpdate)
                                LoadAgentAuthLists();
                        },
                        () => {
                            if (!isUpdate)
                                LoadRequestedClients();
                        });
                });

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadServiceCounter() {
            ObservableCollection<Option> _strCounterList = new ObservableCollection<Option>();
            IsVisible = true;
            if (SysInfo.mServiceCounter?.Count > 0) {
                foreach (var result in SysInfo.mServiceCounter) {
                    _strCounterList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
                }
            }
            ServiceCountLst = _strCounterList;
            wReqStrCounter = LoginInfo.wServiceCounterRid.ToString();
            wDebitStrCounter = LoginInfo.wServiceCounterRid.ToString();

            if (_strCounterList.Count > 0) {
                var reqCounter = _strCounterList.FirstOrDefault(item => item.Key == wReqStrCounter);

                SelectedRequestedStrCounter = reqCounter;
                SelectedDebitStrCounter = reqCounter;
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
                SelectedDepartment = DepartmentLst.FirstOrDefault(w => w.Key == LoginInfo.wDept) ?? DepartmentLst[0];

                _oldStrValues.pReqDepartment = SelectedDepartment.Key;
            }
        }

        private void LoadAgentAuthLists() {
            __tmpassistantBookerLst = new List<GetAgentAuthListsResult>();
            __tmpClientRequestLst = new List<GetAgentAuthListsResult>();
            __tmpDebitClientReqLst = new List<GetAgentAuthListsResult>();
            __tmpOwnerLst = new List<GetAgentAuthList_ByAgentCodeInResult>();
        }

        private void LoadStaffFollwed() {
            __AllstaffFollLst = CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(wDeptFollwedCd, "", LoginInfo.wUsrSysLang);
            StaffFollLst = CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(wDeptFollwedCd, "ACTIVE", LoginInfo.wUsrSysLang);

            wStaffFollwedRid = -1;
        }

        private void LoadRequestedClients() {
            var tempMUsersLists = CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(wDepartmentRequested, "ACTIVE", LoginInfo.wUsrSysLang);
            if (tempMUsersLists?.Count > 0) {
                StaffReqLst = tempMUsersLists;
                __tmpStaffReqLst = tempMUsersLists.Select(s => s).ToList();
            }
        }

        // 此api不能用異步，否則Save后，跟進部門、跟進同事、電話會變成空
        private void LoadDeptStaffFollwed() {
            var _rt = new GetDeptFollowUser_ShareRt {
                pAgentCodeIn = wAccountRequested,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetDeptFollowUsers(_rt);
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                GetDeptFollowUserResult _result = _rp.wLst[0];
                FollowUpDeptCd = DepartmentLst.FirstOrDefault(item => item.Key == _result.wDeptCode);
                wStaffFollwedRid = _result.wUsrRid;
                if (__AllstaffFollLst?.Count > 0 && wStaffFollwedRid > 0)
                    SelectStaffFoll = __AllstaffFollLst.Select(item => new Option { Key = item.wCName, Title = item.wCName + (item.wCName != item.Ename ? item.Ename : string.Empty), KeyID = item.RowID }).FirstOrDefault(item => item.KeyID == wStaffFollwedRid);

            } else {
                FollowUpDeptCd = null;
                wStaffFollwedRid = 0;
                SelectStaffFoll = null;
                wStaffTelephone = string.Empty;
                //wAsstBookerEmail = string.Empty;
            }
        }

        private void LoadServiceCounterAllList() {
            ServiceCounterAllList = CRM.Share.Global.OptionLst.ServiceCounterLst.GetServiceCounterLst();
        }

        private void LoadEvenCodeAllList() {
            EventCodeAllList = CRM.Share.Global.OptionLst.EventCodeLst.GetEvenCodeLstResult(isIncludeTerminate: true);
        }

        private void OnShowTel() {
            __PageAgentCodeIn = UcAgentVM.wAgentCodeIn;
            SearchStr = "CRM - 電話號碼";
            Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase() { });
            SearchStr = "";

        }

        #endregion Function

        #region Event

        private void UcAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "AgentData") {
                if (sender != null) {

                    IsTelMask = true;
                    this.IsBusy2 = true;

                    // 異步加載戶口代理跟進人RollsMary.dbo.mAgentFollow
                    this.LoadAgentFollow(UcAgentVM.AgentData?.wAgentCodeIn);

                    if (UcAgentVM.AgentData?.wAgentCodeIn != null) {
                        wAccountRequested = UcAgentVM.AgentData.wAgentCodeIn;
                        // 此處不能用異步處理，否則如果Get使用戶口比較慢，扣數戶口比較快的時候，使用戶口會把扣數戶口覆蓋掉
                        AccountRequestAgentLst = __repository.GetAgentAuthList_AgentCode(new GetAgentAuthList_AgentCode_ShareRt() { pAgentCode = UcAgentVM.AgentData.wAgentCodeIn, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                        if (AccountRequestAgentLst.msg == "OK") {
                            //Get the account owner
                            var accountOwner = AccountRequestAgentLst.wLst.FirstOrDefault(item => item.wAuthIdentity == AUTH_IDENTITY.OWNER);
                            string _accountOwnerName = (!string.IsNullOrWhiteSpace(accountOwner?.wCName)) ? accountOwner.wCName : string.Empty;

                            //Assistant Booker
                            var _filteredList = AccountRequestAgentLst.wLst.Where(item => item.wAuthIdentity != AUTH_IDENTITY.ASSISTANT &&
                                item.wAuthIdentity != AUTH_IDENTITY.MARKETNG && item.wAuthIdentity != AUTH_IDENTITY.DIRECTOR);

                            AssistantBookerLst = new ObservableCollection<GetAgentAuthListsResult>();
                            //不能在非UI线程更改绑定集合
                            Utils.Invoke(() => AssistantBookerLst.AddRange(_filteredList.Select(agent => new GetAgentAuthListsResult() { wAgentCodeIn = agent.wAgentCodeIn, wCName = agent.wCName, wAuthIdentity = agent.wAuthIdentity })));
                            __tmpassistantBookerLst = AssistantBookerLst.ToList();

                            ComboText = string.Empty;
                            wAssistantBooker = string.Empty;
                            wAssistantBookerPhn = string.Empty;
                            if (!string.IsNullOrWhiteSpace(_accountOwnerName)) {
                                SelectedAssistantBooker = AssistantBookerLst.Where(q => q.wCName == _accountOwnerName && q.wAuthIdentity == AUTH_IDENTITY.OWNER).FirstOrDefault();
                            }

                            // Client Requested
                            ClientRequestLst = new ObservableCollection<GetAgentAuthListsResult>();
                            ClientRequestLst.AddRange(_filteredList.Select(agent => new GetAgentAuthListsResult() { wAgentCodeIn = agent.wAgentCodeIn, wCName = agent.wCName, wAuthIdentity = agent.wAuthIdentity }));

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
                                foreach (var agent in _filteredList) {
                                    DebitClientReqLst.Add(new GetAgentAuthListsResult() { wAgentCodeIn = agent.wAgentCodeIn, wCName = agent.wCName, wAuthIdentity = agent.wAuthIdentity });
                                }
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
                        if (UcAgentVM1.wIsEnabled && !IsInitState) {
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

                    this.IsBusy2 = false;

                    if (!this.IsInitState)
                        this.IsBusy = this.IsBusy2 || UcAgentVM.IsLoadingAgentInfo;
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
            } else if (e.PropertyName == "IsLoadingAgentInfo") {
                if (!this.IsInitState)
                    this.IsBusy = this.IsBusy2 || UcAgentVM.IsLoadingAgentInfo;
            }
        }

        private void UcAgentVM1_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "AgentData") {
                if (sender != null) {
                    if (UcAgentVM1.AgentData != null && UcAgentVM1.AgentData.wAgentCodeIn != null) {
                        IsEnableClientReqDetail = true;
                        wDebitAccount = UcAgentVM1.AgentData.wAgentCodeIn;
                        wDebitAccountName = UcAgentVM1.AgentData.wCName;
                        // 此處不能用異步處理，否則如果Get使用戶口比較慢，扣數戶口比較快的時候，使用戶口會把扣數戶口覆蓋掉
                        DebitAccountRequestLst = __repository.GetAgentAuthList_AgentCode(new GetAgentAuthList_AgentCode_ShareRt() { pAgentCode = UcAgentVM1.AgentData.wAgentCodeIn, bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
                        if (DebitAccountRequestLst.msg.Equals("OK") && DebitAccountRequestLst.wRecordCount > 0) {
                            GetAgentAuthList_ByAgentCodeInResult accountOwner = DebitAccountRequestLst.wLst.Where(obj => obj.wAuthIdentity == AUTH_IDENTITY.OWNER).FirstOrDefault();
                            string accountOwnerName = (accountOwner != null && !string.IsNullOrWhiteSpace(accountOwner.wCName)) ? accountOwner.wCName : string.Empty;
                            var filterDebitAccList = DebitAccountRequestLst.wLst.Where(q => q.wCName == DebitAccountRequestLst.wLst[0].wCName
                                && q.wAuthIdentity != AUTH_IDENTITY.ASSISTANT && q.wAuthIdentity != AUTH_IDENTITY.MARKETNG && q.wAuthIdentity != AUTH_IDENTITY.DIRECTOR);

                            DebitClientReqLst = new ObservableCollection<GetAgentAuthListsResult>();
                            foreach (var agent in filterDebitAccList) {
                                DebitClientReqLst.Add(new GetAgentAuthListsResult() { wAgentCodeIn = agent.wAgentCodeIn, wCName = agent.wCName, wAuthIdentity = agent.wAuthIdentity });
                            }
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

        public async Task SetServiceCounterAndAccount(long pDebitCounterRid, long pReqCounterRid, string pReqAgentCodeIn, string pDebitAgentCodeIn, string pAsstBooker,
                    string pAssBookerTel, long pReqCustomerRid, string pReqDepartment, long pReqUserRid, long pDebitCustomerRid, string pApprovalAgentCodeIn,
                    string pCoordinator, char pIsUser, string pUser, //long pEventCodeRid,
                    string pAsstBookerEmail = "", string pDeptFollwedCd = "", long pStaffFollowRid = -1, string pStaffTelephone = "", string pOwnerAuthTelephone = "", decimal pDepositAmt = 0, DateTime? pDepositDebitDt = null
                    ) {
            // 必須LoadData完成后才能運行後面的值，否則有可能會被 初始化數據覆蓋
            if (this.__loadTask != null)
                await this.__loadTask;

            wDebitStrCounter = pDebitCounterRid.ToString();
            //即使被T掉的数据也能显示出来
            SelectedDebitStrCounter = ServiceCounterAllList?.Where(item => item.RowID.ToString() == wDebitStrCounter).Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }).FirstOrDefault();

            wReqStrCounter = pReqCounterRid.ToString();
            //即使被T掉的数据也能显示出来
            SelectedRequestedStrCounter = ServiceCounterAllList?.Where(item => item.RowID.ToString() == wReqStrCounter).Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }).FirstOrDefault(); ;

            wAccountRequested = pReqAgentCodeIn;
            wDebitAccount = pDebitAgentCodeIn;
            wClientRequested = pReqCustomerRid.ToString();

            wDepartmentRequested = pReqDepartment;
            if (!string.IsNullOrEmpty(pReqDepartment) && DepartmentLst?.Count > 0) {
                SelectedDepartment = DepartmentLst.FirstOrDefault(item => item.Key == pReqDepartment);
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

            // 1. 戶口更新，默認同步的方式獲取戶口資料（如果時間過長，界面會出現長時間的無響應），此處改為異步賦值
            // 2. 要先給使用戶口賦值，再給扣數戶口賦值，否則扣數戶口可能會被使用戶口覆蓋（聯動，兩個戶口不一樣的時候會顯示錯誤）
            // 此處需要把IsInitState初始化為True后再給UcAgentVM.wAgentCodeIn賦值（不產生聯動關係，UcAgentVM1.wAgentCodeIn有屬於自己的值），最後再還原原來的IsInitState值
            // 否則在Save之後，因為異步、戶口聯動關係，當【退出】Window時，總是提示叫保存
            bool _oldIsInitial = this.IsInitState;
            this.IsInitState = true;
            await Task.Factory.StartNew(() => UcAgentVM.wAgentCodeIn = pReqAgentCodeIn).ContinueWith(task => UcAgentVM1.wAgentCodeIn = pDebitAgentCodeIn);
            this.IsInitState = _oldIsInitial;

            var _rt = new GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt() {
                pAgentCodeIn = _commaSeparatedAgentCodeIn,
                pwType = "",
                pwStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Factory.StartNew(() => __repository.GetAgentAuthList_ByAgentCodeInForPassenger(_rt));
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                if (!string.IsNullOrEmpty(wClientRequested)) {
                    var _result = _rp.wLst.FirstOrDefault(item => item.wAgentCodeIn == wClientRequested);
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
                    var _result = _rp.wLst.FirstOrDefault(item => item.wAgentCodeIn == wDebitClientAccount);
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
                    var _result = _rp.wLst.FirstOrDefault(item => item.wAgentCodeIn == pApprovalAgentCodeIn);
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
                var rt = new GetMUsr_ById_ShareRt() {
                    pRowId = Convert.ToInt64(wStaffRequested),
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var rp = await Task.Factory.StartNew(() => __repository.GetMUsr_ById(rt));
                if (rp?.msg == "OK" && rp.wLst?.Length > 0) {
                    cmbStaffReqText = rp.wLst[0].wCName;
                    wStaffRequestedName = rp.wLst[0].wCName;
                    if (__AllStaffReqLst?.Count > 0 && !string.IsNullOrEmpty(wStaffRequestedName))
                        SelectedStaffReq = __AllStaffReqLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID, wDescr = lst.wUsrId }).FirstOrDefault(obj => obj.KeyID == Convert.ToInt64(wStaffRequested));
                } else {
                    cmbStaffReqText = string.Empty;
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
            if (!string.IsNullOrEmpty(pDeptFollwedCd) && DepartmentLst?.Count > 0) {
                FollowUpDeptCd = DepartmentLst.FirstOrDefault(dl => dl.Key == pDeptFollwedCd);
            }

            if (StaffFollLst?.Count > 0) {
                var _lst = StaffFollLst.Where(item => item.RowID.Equals(pStaffFollowRid));
                if (_lst.Any()) {
                    StaffFollwedText = _lst.FirstOrDefault().wCName;
                }
            }

            wStaffFollwedRid = pStaffFollowRid;
            //if (StaffFollLst != null && StaffFollLst.Count > 0 && wStaffFollwedRid > 0)
            //    SelectStaffFoll = StaffFollLst.Select(lst => new Option { Key = lst.wCName, Title = lst.wCName + lst.Ename, KeyID = lst.RowID }).ToList().Where(obj => obj.KeyID == wStaffFollwedRid).FirstOrDefault();
            if (__AllstaffFollLst?.Count > 0 && wStaffFollwedRid > 0)
                SelectStaffFoll = __AllstaffFollLst.Select(item => new Option { Key = item.wCName, Title = item.wCName + (item.wCName != item.Ename ? item.Ename : string.Empty), KeyID = item.RowID }).FirstOrDefault(item => item.KeyID == wStaffFollwedRid);
            wStaffTelephone = pStaffTelephone;
            wOwnerAuthTelephone = pOwnerAuthTelephone;
            wAssistantBookerPhn = pAssBookerTel;
            wDepositAmt = pDepositAmt;
            wDepositDebitDate = pDepositDebitDt ?? DateTime.Today;
            wCoordinator = pCoordinator;
            IsUser = pIsUser == 'Y' ? true : false;
            wUser = pUser;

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
            _oldStrValues.pCoordinator = pCoordinator;
            _oldStrValues.pIsUser = pIsUser;
            _oldStrValues.pUser = pUser;
            if (!string.IsNullOrEmpty(wDebitStrCounter))
                _oldStrValues.pDebitCounterRid = Convert.ToInt64(wDebitStrCounter);
            if (!string.IsNullOrEmpty(wReqStrCounter))
                _oldStrValues.pReqCounterRid = Convert.ToInt64(wReqStrCounter);
        }

        public async void SetOwner() {
            var _rt = new GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt() {
                pAgentCodeIn = wOwnerCode,
                pwType = "",
                pwStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Factory.StartNew(() => __repository.GetAgentAuthList_ByAgentCodeInForPassenger(_rt));
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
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
                (_oldStrValues.pDepositAmt != wDepositAmt) ||
                _oldStrValues.pStaffFollwedRid != wStaffFollwedRid ||
                _oldStrValues.pEventCodeRid != wEventCodeRid ||
                CompareLongAndString(_oldStrValues.pDebitCounterRid, string.IsNullOrEmpty(wDebitStrCounter) ? "-1" : wDebitStrCounter) ||
                CompareLongAndString(_oldStrValues.pDebitCustomerRid, wDebitClientAccount) ||
                CompareLongAndString(_oldStrValues.pReqCounterRid, wReqStrCounter) ||
                CompareLongAndString(_oldStrValues.pReqCustomerRid, wClientRequested) ||
                CompareLongAndString(_oldStrValues.pReqUserRid, wStaffRequested) ||
                (IsShowDepositAmt && _oldStrValues.pDepositDebitDate != wDepositDebitDate) ||
                CompareStringAndString(_oldStrValues.pCoordinator, wCoordinator) ||
                CompareStringAndString(_oldStrValues.pUser, wUser) ||
                CompareStringAndString(_oldStrValues.pIsUser.ToString(), IsUser ? "Y" : "N")) {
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
            _oldStrValues.pCoordinator = wCoordinator;
            _oldStrValues.pIsUser = IsUser ? 'Y' : 'N';
            _oldStrValues.pUser = wUser;
            if (SelectedEventCode != null)
                _oldStrValues.pEventCodeRid = long.Parse(SelectedEventCode.Key);
            //_oldStrValues.pEventCodeRid = wEventCodeRid;
        }





        #endregion Event

        private void LoadAgentFollow(string pAgentCodeIn) {
            this.__isMDAgent = false;
            this.__isMDFollow = false;

            if (!string.IsNullOrWhiteSpace(pAgentCodeIn)) {
                var _rt = new GetAgentFollowLstRt {
                    pAgentCodeLst = new[] { pAgentCodeIn },
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = __repository.GetAgentFollowLst(_rt);

                if (_rp?.wLst?.Length > 0) {
                    // MD轉介玩家
                    this.__isMDAgent = _rp.wLst.Any(item => item.wAgentType == "GAMBLERS" && item.wDeptCd == "DEVELOP");
                    // MD跟進戶口
                    this.__isMDFollow = true; //_rp.wLst.Any(item => item.wDeptCd == "DEVELOP");
                }
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET") {
                IsTelMask = false;
            }
        }
    }
}