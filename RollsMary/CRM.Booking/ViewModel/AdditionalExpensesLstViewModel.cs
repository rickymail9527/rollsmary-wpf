using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Helper;
using CRM.Share.Service;
using CRM.Share.ShareService;
using CRM.Share.View.Popup;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    internal class AdditionalExpensesLstViewModel : ViewModelBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AdditionalExpensesLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private DateTime? __fromDebitDtKey = DateTime.MinValue;
        private DateTime? __toDebitDtKey = DateTime.MaxValue;
        private IBookingRepository __repository;
        private IShareRepository __shareRepository;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
        private long? __expenseSubTypeKey = 0;
        private long? __expenseTypeKey = 0;
        private string __debitAgentCodeInKey;
        private string __followUpDeptCodeKey = string.Empty;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __orderNoKey = string.Empty;
        private string __refNoKey = string.Empty;
        private string __reqAgentCodeInKey = string.Empty;
        private string __reqDeptCodeKey = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private ActionBookingAdditionalExpensesRt __actionAdditionalExpensesResultData;
        public ActionBookingAdditionalExpensesRt ActionAdditionalExpensesResultData {
            get {
                return __actionAdditionalExpensesResultData;
            }
            set {
                Set(() => ActionAdditionalExpensesResultData, ref __actionAdditionalExpensesResultData, value);
            }
        }

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        private DataList<Option> __expenseSubTypeLst;
        public DataList<Option> ExpenseSubTypeLst {
            get { return __expenseSubTypeLst; }
            set {
                Set(() => ExpenseSubTypeLst, ref __expenseSubTypeLst, value);
            }
        }

        private DataList<Option> __expenseTypeLst;
        public DataList<Option> ExpenseTypeLst {
            get { return __expenseTypeLst; }
            set {
                Set(() => ExpenseTypeLst, ref __expenseTypeLst, value);
            }
        }

        private DataList<Option> __followUpDeptCodeLst;
        public DataList<Option> FollowUpDeptCodeLst {
            get { return __followUpDeptCodeLst; }
            set {
                Set(() => FollowUpDeptCodeLst, ref __followUpDeptCodeLst, value);
            }
        }

        private DataList<Option> __reqDeptCodeLst;
        public DataList<Option> ReqDeptCodeLst {
            get { return __reqDeptCodeLst; }
            set {
                Set(() => ReqDeptCodeLst, ref __reqDeptCodeLst, value);
            }
        }

        private DataList<Option> __serviceCounterLst;
        public DataList<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set {
                Set(() => ServiceCounterLst, ref __serviceCounterLst, value);
            }
        }

        private ICommand __deleteData;
        public ICommand DeleteData {
            get {
                if (__deleteData == null)
                    __deleteData = new RelayCommand<object>((param) => DeleteAdditionalExpensesData(param));

                return __deleteData;
            }
        }

        private ICommand __editData;
        public ICommand EditData {
            get {
                if (__editData == null) {
                    __editData = new RelayCommand<object>((param) => EditAdditionalExpensesData(param));
                }
                return __editData;
            }
        }

        private ICommand __sendSMS;
        public ICommand sendSMS {
            get {
                if (__sendSMS == null)
                    __sendSMS = new RelayCommand<object>((param) => SendSMS(param));

                return __sendSMS;
            }
        }

        private ObservableCollection<GetAdditionalExpenseLstResult> __additionalExpenseInfoData;
        public ObservableCollection<GetAdditionalExpenseLstResult> AdditionalExpenseInfoData {
            get { return __additionalExpenseInfoData; }
            set {
                Set(() => AdditionalExpenseInfoData, ref __additionalExpenseInfoData, value);
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private ObservableCollection<SeteVoucherResult> __voucherLstData;
        public ObservableCollection<SeteVoucherResult> VoucherLstData {
            get { return __voucherLstData; }
            set { Set(() => VoucherLstData, ref __voucherLstData, value); }
        }

        //Search Panel Binding
        private SearchPanelViewModel __spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    // Assign ItemList later in Preload()
                    __spvm = new SearchPanelViewModel(this.FunctionCd) {
                        ItemList = new DataList<Option>(),
                        SelectedItem = new Option(),
                        ItemListConfig = true
                    };
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadServiceCounter();
                    LoadDepartment();
                    LoadExpenseType();
                    LoadExpenseSubType();
                    LoadStatus();
                    //ExpenseSubTypeLst = new DataList<Option>();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRefNo",
                            pControl = SearchControl.Text1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryRefNo
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pFromDebitDt",
                            pControl = SearchControl.DateTimePeriod,
                            pSeq = 2,
                            pVisibility = true,
                            pDatePeriod_txtDatePeriod = Lang.txtDebitDate,
                            pDatePeriod_IsShowDateShift = false,
                            pDatePeriod_IsShowTime = false
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pReqAgentCodeIn",
                            pControl = SearchControl.AgentCode,
                            pSeq = 3,
                            pVisibility = true,
                            pAgentCode_Text = Lang.txtQueryReqAgentCode_Display
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDebitAgentCodeIn",
                            pControl = SearchControl.AgentCode2,
                            pSeq = 4,
                            pVisibility = true,
                            pAgentCode_Text = Lang.txtQueryAgentCode_Display
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDebitCounterRidXML",
                            pControl = SearchControl.UcList1,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ServiceCounterLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryDebitServiceCounter,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pReqDeptCode",
                            pControl = SearchControl.UcList2,
                            pSeq = 6,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ReqDeptCodeLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryReqDepartment,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pFollowUpDeptCode",
                            pControl = SearchControl.UcList3,
                            pSeq = 7,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = FollowUpDeptCodeLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryDeptFollwedCd,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pOrderNo",
                            pControl = SearchControl.Text2,
                            pSeq = 8,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryOrderNo
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pExpenseType",
                            pControl = SearchControl.UcList4,
                            pVisibility = true,
                            pSeq = 9,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ExpenseTypeLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryExpenseTypeName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pExpenseSubType",
                            pControl = SearchControl.UcList5,
                            pVisibility = true,
                            pSeq = 10,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ExpenseSubTypeLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryExpenseSubtypeName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pBookingStatusXML",
                            pControl = SearchControl.UcList6,
                            pVisibility = true,
                            pSeq = 11,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = StatusLst.ToList(),
                            pUcList_ItemListName = Lang.wStatus,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    // Assign ItemList later in Preload()
                    // Name must be CustomQueryView
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "CustomQueryView",
                            pControl = SearchControl.UcList7,
                            pUcList_ItemListName = Lang.txtVisibleColumn,
                            pVisibility = true,
                            pSeq = 12,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = new List<Option>(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.CheckBox
                        });

                    __spvm.UcAgentCodeVM.IsPopup = false;
                    __spvm.UcAgentCodeVM.IsShowAgentRemark = false;

                    __spvm.UcAgentCodeVM2.IsPopup = false;
                    __spvm.UcAgentCodeVM2.IsShowAgentRemark = false;

                    __spvm.UcList4VM.PropertyChanged -= UcList4VM_PropertyChanged;
                    __spvm.UcList4VM.PropertyChanged += UcList4VM_PropertyChanged;
                }
                return __spvm;
            }
        }

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageSize = 100;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        #region Custom Query
        private bool __sortedCustomQueryColumnAcsc = false;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set {
                Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value);
            }
        }

        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get {
                if (__customQueryData == null)
                    __customQueryData = new CustomQueryView();
                return __customQueryData;
            }
        }

        private Option __visibleCustomQueryColumn;
        public Option VisibleCustomColumn {
            get { return __visibleCustomQueryColumn; }
            set {
                Set(() => VisibleCustomColumn, ref __visibleCustomQueryColumn, value);
                RaisePropertyChanged("VisibleCustomColumn");
            }
        }

        private string __sortedCustomQueryColumn = "";
        public string SortedCustomQueryColumn {
            get { return __sortedCustomQueryColumn; }
            set {
                Set(() => SortedCustomQueryColumn, ref __sortedCustomQueryColumn, value);
            }
        }

        private string __sortedCustomQueryColumnName = "";
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set {
                Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value);
            }
        }
        #endregion Custom Query
        #endregion PROPERTY

        #region CONSTRUCTOR
        public AdditionalExpensesLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
            __shareRepository = new ShareRepository();
        }
        #endregion CONSTRUCTOR

        #region ASYNC CALLS
        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(__UcPagerVM.PageNum, __UcPagerVM.PageSize);
            if (list?.Any() == true) {
                AdditionalExpenseInfoData = new ObservableCollection<GetAdditionalExpenseLstResult>(list);
                __UcPagerVM.RecordCount = AdditionalExpenseInfoData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (AdditionalExpenseInfoData != null)
                    AdditionalExpenseInfoData.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetAdditionalExpenseLstResult[]> LoadData(int pageNum, int pageSize) {
            var request = new GetAdditionalExpenseRt() {
                pOrderNo = __orderNoKey,
                pFromDebitDt = __fromDebitDtKey,
                pToDebitDt = __toDebitDtKey,
                pDebitAgentCodeIn = __debitAgentCodeInKey,
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pReqDeptCd = __reqDeptCodeKey,
                pFollowUpDeptCd = __followUpDeptCodeKey,
                pExpenseType = __expenseTypeKey,
                pExpenseSubType = __expenseSubTypeKey,
                pRefNo = __refNoKey,
                pReqAgentCodeIn = __reqAgentCodeInKey,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                pSort = SortedCustomQueryColumn,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize
            };

            try {
                var response = await __repository.GetAdditionalExpenseLstAsync(request);
                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        var list = response.wLst;

                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("wDebitDt_DESC|") == 0) {
                                list = list.OrderByDescending(s => s.wDebitDt).ToArray();
                            } else if (_sort.IndexOf("|wDebitDt|") == 0) {
                                list = list.OrderBy(s => s.wDebitDt).ToArray();
                                //} else if (_sort.IndexOf("|wBookingRefNo_DESC|") == 0) {
                                //    list = list.OrderByDescending(s => s.wBookingNo).ToArray();
                                //} else if (_sort.IndexOf("|wBookingRefNo|") == 0) {
                                //    list = list.OrderBy(s => s.wBookingNo).ToArray();
                            } else if (_sort.IndexOf("|wDebitServiceCounter_DESC|") == 0) {
                                list = list.OrderByDescending(s => s.wDebitServiceCounter).ToArray();
                            } else if (_sort.IndexOf("|wDebitServiceCounter|") == 0) {
                                list = list.OrderBy(s => s.wDebitServiceCounter).ToArray();
                            } else if (_sort.IndexOf("|wAgentCode_Display_DESC|") == 0) {
                                list = list.OrderByDescending(s => s.wAgentCode_Display).ToArray();
                            } else if (_sort.IndexOf("|wAgentCode_Display|") == 0) {
                                list = list.OrderBy(s => s.wAgentCode_Display).ToArray();
                                //} else if (_sort.IndexOf("|wDebitClient_DESC|") == 0) {
                                //    list = list.OrderByDescending(s => s.wDebitClient).ToArray();
                                //} else if (_sort.IndexOf("|wDebitClient|") == 0) {
                                //    list = list.OrderBy(s => s.wDebitClient).ToArray();
                            } else if (_sort.IndexOf("|wPaymentMethod_DESC|") == 0) {
                                list = list.OrderByDescending(s => s.wPaymentMethod).ToArray();
                            } else if (_sort.IndexOf("|wPaymentMethod|") == 0) {
                                list = list.OrderBy(s => s.wPaymentMethod).ToArray();
                            } else if (_sort.IndexOf("|wTotalAmt_DESC|") == 0) {
                                list = list.OrderByDescending(s => s.wTotalAmt).ToArray();
                            } else if (_sort.IndexOf("|wTotalAmt|") == 0) {
                                list = list.OrderBy(s => s.wTotalAmt).ToArray();
                            } else if (_sort.IndexOf("|wOrderNo_DESC|") == 0) {
                                list = list.OrderByDescending(s => s.wOrderNo).ToArray();
                            } else if (_sort.IndexOf("|wOrderNo|") == 0) {
                                list = list.OrderBy(s => s.wOrderNo).ToArray();
                            } else if (_sort.IndexOf("|wExpenseTypeName_DESC|") == 0) {
                                list = list.OrderByDescending(s => s.wExpenseTypeName).ToArray();
                            } else if (_sort.IndexOf("|wExpenseTypeName|") == 0) {
                                list = list.OrderBy(s => s.wExpenseTypeName).ToArray();
                            } else if (_sort.IndexOf("|wExpenseSubtypeName_DESC|") == 0) {
                                list = list.OrderByDescending(s => s.wExpenseSubtypeName).ToArray();
                            } else if (_sort.IndexOf("|wExpenseSubtypeName|") == 0) {
                                list = list.OrderBy(s => s.wExpenseSubtypeName).ToArray();
                            } else if (_sort.IndexOf("|wBookingStatus|") == 0) {
                                list = list.OrderByDescending(s => s.wBookingStatus).ToArray();
                            } else if (_sort.IndexOf("|wBookingStatus|") == 0) {
                                list = list.OrderBy(s => s.wBookingStatus).ToArray();
                            }
                        }

                        return list;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + response.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return null;
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadData(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetAdditionalExpenseLstResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }
        #endregion ASYNC CALLS

        #region OVERRIDE FUNCTIONS
        public override bool Before_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);

            #region Custom Query
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList7VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList7VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetAdditionalExpenseLstResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            __spvm.PropertyChanged -= SPVM_PropertyChanged;
            __spvm.PropertyChanged += SPVM_PropertyChanged;

            if (__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion Custom Query

            LoadData();
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetAdditionalExpenseLstResult);
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = new GetAdditionalExpenseLstResult(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "ActionAdditionalExpenses";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, ActionType.INSERT);
            LoadData();
        }

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetAdditionalExpenseLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion Custom Query

            LoadData();
            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            GetFilterResult(false);
            __UcPagerVM.PageNum = 1;
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ADDITIONALEXPENSESLST;
            ModuleTitle = "ADDITIONALEXPENSESLST";
            TitleName = Lang.typeADDITIONALEXPENSESLST_Core;
            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region EVENTS
        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }
        #endregion EVENTS

        #region PRIVATE FUNCTIONS
        private void DeleteAdditionalExpensesData(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void EditAdditionalExpensesData(object pRecord) {
            GetAdditionalExpenseLstResult _rec = pRecord as GetAdditionalExpenseLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = _rec.wBookingRefRid > 0 ? _rec.wBookingRefRid : _rec.wBookingRid;
            _param.bPageActionType = "ActionAdditionalExpenses";
            CreatePopup(typeof(AdditionalExpensesInfoDtlView), "", _param, true, _param.bActionType);
            LoadData();
        }

        private void GetFilterResult(bool pIsInit) {
            __debitAgentCodeInKey = null;
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __expenseSubTypeKey = null;
            __expenseTypeKey = null;
            __followUpDeptCodeKey = null;
            __fromDebitDtKey = null;
            __orderNoKey = null;
            __refNoKey = null;
            __reqAgentCodeInKey = null;
            __reqDeptCodeKey = null;
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            __toDebitDtKey = null;

            if (!pIsInit) {
                __debitAgentCodeInKey = __spvm.UcAgentCodeVM2.wAgentCodeIn;
                __expenseSubTypeKey = long.Parse(__spvm.UcList5VM.Key ?? "0");
                __expenseTypeKey = long.Parse(__spvm.UcList4VM.Key ?? "0");
                __followUpDeptCodeKey = __spvm.UcList3VM.Key;
                __orderNoKey = __spvm.wText2;
                __refNoKey = __spvm.wText1;
                __reqAgentCodeInKey = __spvm.UcAgentCodeVM.wAgentCodeIn;
                __reqDeptCodeKey = __spvm.UcList2VM.Key;

                if (__spvm.UcDateTimePeriodVM.wFmDate != null)
                    __fromDebitDtKey = __spvm.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (__spvm.UcDateTimePeriodVM.wToDate != null)
                    __toDebitDtKey = __spvm.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                __spvm.UcList1VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                __spvm.UcList6VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });
            }
        }

        private void LoadDepartment() {
            try {
                DataList<Option> _departmentLst = new DataList<Option>();
                _departmentLst.Add(new Option { Title = string.Empty, Key = string.Empty });

                if (DepartmentLst.OptionsForRealDept != null && DepartmentLst.OptionsForRealDept.Count > 0) {
                    foreach (Option _result in DepartmentLst.OptionsForRealDept.ToList())
                        _departmentLst.Add(new Option { Title = _result.Key.Trim() + " - " + _result.Title.Trim(), Key = _result.Key.ToString() });
                }

                ReqDeptCodeLst = _departmentLst;
                FollowUpDeptCodeLst = _departmentLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadExpenseSubType() {
            IsBusy = true;
            try {
                DataList<Option> _expenseSubTypeLst = new DataList<Option>();
                _expenseSubTypeLst.Add(new Option { Title = string.Empty, Key = "0" });

                if (__expenseTypeKey > 0) {
                    GetExpenseSubType_ShareRp _u = __shareRepository.GetExpenseSubtype(new GetExpenseSubtype_ShareRt() { wExpenseTypeId = (long)__expenseTypeKey });
                    if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                        foreach (GetExpenseSubtypeResult _result in _u.wLst.ToList().OrderBy(obj => obj.wCode)) {
                            _expenseSubTypeLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                        }
                    }
                }

                ExpenseSubTypeLst = _expenseSubTypeLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadExpenseType() {
            IsBusy = true;
            try {
                DataList<Option> _expenseTypeLst = new DataList<Option>();
                _expenseTypeLst.Add(new Option { Title = string.Empty, Key = "0" });
                GetExpenseType_ShareRp _u = __shareRepository.GetExpenseType(new GetExpenseType_ShareRt() { pName = null, pwCode = null, bPageSize = int.MaxValue, pwExpenseCategory = null, pStatus = "A" });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetExpenseType_ShareResult _result in _u.wLst.OrderBy(obj => obj.wCode)) {
                        _expenseTypeLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                    }
                }

                ExpenseTypeLst = _expenseTypeLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadServiceCounter() {
            IsBusy = true;
            try {
                DataList<Option> _serviceCounterLst = new DataList<Option>();

                if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                    foreach (mServiceCounterModel _result in SysInfo.mServiceCounter.ToList())
                        _serviceCounterLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                }

                ServiceCounterLst = _serviceCounterLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("ADDITIONAL_EXPENSES_STATUS", false);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadVocherLst(List<GeteVoucherResult> pResult) {
            VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            SeteVoucherResult rt;
            if (pResult != null && pResult.Count > 0) {
                foreach (GeteVoucherResult item in pResult) {
                    rt = new SeteVoucherResult();
                    rt.RowID = item.RowID;
                    rt.wBookingRid = item.wBookingRid;
                    rt.wVoucherRid = item.wVoucherRid;
                    rt.wStatus = "T";
                    rt.wUpdBy = item.wUpdBy;
                    VoucherLstData.Add(rt);
                }
            }
        }

        private void LoadVoucher(long pBookingRid) {
            GeteVoucherRp _eVoucherLst = __repository.GeteVoucher(new GeteVoucherRt() { pwBookingRid = pBookingRid });
            if (_eVoucherLst.wRecordCount > 0) {
                LoadVocherLst(_eVoucherLst.wLst.ToList());
            } else {
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
            }
        }

        private void OnDeleteData(GetAdditionalExpenseLstResult pRecord) {
            IsBusy = true;
            try {
                GetAdditionalExpenseLstResult result = pRecord;
                VoucherLstData = new ObservableCollection<SeteVoucherResult>();
                ActionBookingAdditionalExpensesRt _rt = new ActionBookingAdditionalExpensesRt();
                ActionAdditionalExpensesResultData = new ActionBookingAdditionalExpensesRt();
                ActionAdditionalExpensesResultData.pAdditionalExpenses = new GetAdditionalExpenseResult();

                SetAdditionalExpensesDetails(result);
                SetBookingActivityLogForDelete(result);
                LoadVoucher(result.wBookingRefRid);
                if (VoucherLstData != null && VoucherLstData.Count > 0) {
                    ActionAdditionalExpensesResultData.pVoucherResult = VoucherLstData.ToArray();
                }
                _rt = ActionAdditionalExpensesResultData;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;

                ActionBookingAdditionalExpensesRp _rp = __repository.ActionBookingAdditionalExpenses(_rt, result.wBookingRefRid, ActionType.DELETE);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Additional Expenses Booking", ParamIn.bActionType.ToString(), _rp.msg));
                }
                //else {
                //    CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                //        bPageActionType = SMSTemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND,
                //        bRowID = result.wBookingRefRid,
                //        bRefNo = "SMS_CRM_ADDITIONALEXPENSESBOOKING",
                //        bGuid = LoginInfo.wUserRid.ToString() ?? ""
                //    });
                //}
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Additional Expenses Booking", ex.Message));
            }
            LoadData();
        }

        private void SendSMS(object pRecord) {
            try {
                GetAdditionalExpenseLstResult result = pRecord as GetAdditionalExpenseLstResult;
                // Send SMS
                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = SMSTemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING,
                    bRowID = result.wBookingRefRid,
                    bRefNo = "SMS_CRM_ADDITIONALEXPENSESBOOKING"
                }, true);
                //-----------------------------------------------------------------
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Additional Expense Booking", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void SetAdditionalExpensesDetails(GetAdditionalExpenseLstResult result) {
            ActionAdditionalExpensesResultData.pAdditionalExpenses.RowID = result.RowID;
            if (!string.IsNullOrEmpty(result.wBookingStatus) && result.wBookingStatus == "C") {
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "RF";
            } else {
                ActionAdditionalExpensesResultData.pAdditionalExpenses.wBookingStatus = "CL";
            }
            ActionAdditionalExpensesResultData.pAdditionalExpenses.wStatus = 'T';
            //ActionAdditionalExpensesResultData.pAdditionalExpenses.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
            ActionAdditionalExpensesResultData.pAdditionalExpenses.wUpdBy = base.UpdateUserRid ?? 0;
            ActionAdditionalExpensesResultData.pAdditionalExpenses.wUpdDt = DateTime.Now;
            //ActionAdditionalExpensesResultData.pAdditionalExpenses.wIsUseBlackCard = result.wIsUseBlackCard;

            ActionAdditionalExpensesResultData.pBookingResult = new SetBookingResult();
            ActionAdditionalExpensesResultData.pBookingResult.RowID = result.wBookingRefRid;
            //ActionAdditionalExpensesResultData.pBookingResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
            ActionAdditionalExpensesResultData.pBookingResult.wUpdBy = base.UpdateUserRid ?? 0;
            ActionAdditionalExpensesResultData.pBookingResult.wCancelBy = LoginInfo.wUserRid.GetValueOrDefault();
        }

        private void SetBookingActivityLogForDelete(GetAdditionalExpenseLstResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(x => x.wType == "BOOKING_CATEGORY" && x.wStatus == 'A').ToList()) {
                    if (item.wTitle.ToUpper().Equals("ADDITIONALEXPENSES")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "ADDITIONALEXPENSES";
            }
        }

        #region Custom Query
        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in __spvm.UcList7VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList7VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList7VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnSPVMSelectedItemPropertyChanged will handle category selection
        /// However, reset will also trigger this method
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnSPVMSelectedItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetAdditionalExpenseLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                GetFilterResult(false);
                __UcPagerVM.PageNum = 1;
                //LoadData(); This command is run inside __UcPagerVM Property Changed.
                __spvm.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList7VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList7VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event SPVM_PropertyChanged will handle spvm property notification
        /// This must be created before event OnSPVMSelectedItemPropertyChanged so that category notification can be received
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void SPVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            SearchPanelViewModel _item = sender as SearchPanelViewModel;
            if (e.PropertyName != "SelectedItem" || _item.SelectedItem == null)
                return;

            _item.SelectedItem.PropertyChanged -= OnSPVMSelectedItemPropertyChanged;
            _item.SelectedItem.PropertyChanged += OnSPVMSelectedItemPropertyChanged;
        }
        #endregion Custom Query

        private void UcList4VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            __expenseTypeKey = long.Parse(__spvm.UcList4VM.Key ?? "0");
            LoadExpenseSubType();
            __spvm.UcList5VM.ItemList = ExpenseSubTypeLst.ToList();
        }
        #endregion PRIVATE FUNCTIONS
    }
}