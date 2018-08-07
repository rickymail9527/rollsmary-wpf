using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class GiftLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            //__spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<GiftLstViewModel>(TypeKey);
            /**************************************************************/
        }


        #region private properties
        private IMarketingRepository __repository;
        #endregion private properties

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageSize = 20;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        public GiftLstViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRM_GIFTLST;
            ModuleTitle = TitleName = Lang.typeCRM_GIFTLST_Core;
            base.Set_ViewModel();

        }
        public override void Preload() {

            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);

            //LoadData();

            if (ParamIn != null) {
                __SearchAgentCodeIn = ParamIn.bAgentCodeIn;
                Set_CommandEnable(CommandLst.ExportCommand, false);
                Set_CommandEnable(CommandLst.SearchCommand, false);
                LoadData();
            }

            // Run_Base_Command(CommandLst.SearchCommand);


            base.Preload();
        }

        #region Command
        public override void Run_ResetCommand() {
            //__spvm?.Reset();
            LoadData();
            // Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();
            //__serivceCouterKey = __spvm.UcList1VM.Key;
            //__GiftTypeKey = __spvm.UcList2VM.Key;
            //__deptCd = __spvm.UcList3VM.Key;
            //__fromDateKey = (__spvm.UcDateTimePeriodVM != null) ? __spvm.UcDateTimePeriodVM.wFmDate : null;
            //__toDateKey = (__spvm.UcDateTimePeriodVM != null) ? __spvm.UcDateTimePeriodVM.wToDate : null;

            //__reasonCd = __spvm.UcList4VM.Key;
            //__receivedKey = Convert.ToChar(__spvm.UcList5VM.Key);
            //__statusKey = __spvm.UcList6VM.Key;

            //SearchStr_Org = __spvm.GetSearchStr();
            __UcPagerVM.PageNum = 1;

            base.Run_SearchCommand();
        }

        public async override void Run_ExportCommand() {
            //try {
            //    this.IsBusy = true;

            //    var _rt = new GetRptGiftRt() {
            //        //pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.AgentData == null ? "" : SearchPanelVM.UcAgentCodeVM.AgentData.wAgentCodeIn,
            //        //pReqCounterRid = string.IsNullOrEmpty(__spvm.UcList1VM.Key) ? 0 : Func.ConvertStringToInt64(__spvm.UcList1VM.Key),
            //        //pType = __spvm.UcList2VM.Key,
            //        //pDeptCd = __spvm.UcList3VM.Key,
            //        //pDateFrom = (__spvm.UcDateTimePeriodVM != null) ? __spvm.UcDateTimePeriodVM.wFmDate : null,
            //        //pDateTo = (__spvm.UcDateTimePeriodVM != null) ? __spvm.UcDateTimePeriodVM.wToDate : null,
            //        //pReasonCd = __spvm.UcList4VM.Key,
            //        //pIsReceived = Convert.ToChar(__spvm.UcList5VM.Key),
            //        //pStatus = string.IsNullOrEmpty(__spvm.UcList6VM.Key) ? ' ' : Convert.ToChar(__spvm.UcList6VM.Key),
            //        bLangCd = LoginInfo.wUsrSysLang,
            //        bIp = LoginInfo.wCurrentIp

            //    };

            //    var _rp = await Task.Factory.StartNew(() => this.__repository.GetRptGift(_rt));

            //    if (_rp.msg == "OK" && _rp.pData?.Length > 0) {
            //        Open_Files(_rp.pData, FunctionCd, ExportFileType.EXCEL, 0);
            //    } else {
            //        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            //    }
            //} catch (Exception e) {
            //    this.ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            //} finally {
            //    this.IsBusy = false;
            //}
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bAgentCodeIn = __SearchAgentCodeIn, bData = GiftLstData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.CRM_GIFTDTL };
            //  CreatePopup(typeof(GiftDtlView), "", _param, true, ActionType.UPDATE);
            CreatePopup("CRM.Marketing.dll", "CRM.Marketing.View.GiftDtlView", "MEMBERCARD_RTN", _param, true, ActionType.INSERT, true, false);

            Run_Base_Command(CommandLst.SearchCommand);
        }
        #endregion

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        #region GridCommand

        #region EditBookingAirTicketCommand

        private ICommand __editGrid;
        public ICommand editGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return __editGrid;
            }
        }

        private void EditData(object pRecord) {
            GetGiftLstResult _rec = pRecord as GetGiftLstResult;
            ModelBase _param = new ModelBase() { bAgentCodeIn = __SearchAgentCodeIn, bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CORPEVENTLST, bRowID = (pRecord as GetGiftLstResult).RowID };
            //     CreatePopup(typeof(GiftDtlView), "", _param, true, _param.bActionType);

            CreatePopup("CRM.Marketing.dll", "CRM.Marketing.View.GiftDtlView", "MEMBERCARD_RTN", _param, true, ActionType.EDIT, true, false);

            LoadData();
        }

        #endregion


        #endregion

        //Grid Command


        #region Data Binding
        private ObservableCollection<GetGiftLstResult> __GiftLstData;
        public ObservableCollection<GetGiftLstResult> GiftLstData {
            get { return __GiftLstData; }
            set { Set(() => GiftLstData, ref __GiftLstData, value); }
        }

        private ObservableCollection<Option> _DepartmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this._DepartmentLst; }
            set {
                Set(() => DepartmentLst, ref _DepartmentLst, value);
            }
        }


        private ObservableCollection<Option> _ServiceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return this._ServiceCounterLst; }
            set {
                Set(() => ServiceCounterLst, ref _ServiceCounterLst, value);
            }
        }

        private ObservableCollection<Option> _CurrencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this._CurrencyLst; }
            set {
                Set(() => CurrencyLst, ref _CurrencyLst, value);
            }
        }

        private ObservableCollection<Option> __GiftTypeLst;
        public ObservableCollection<Option> GiftTypeLst {
            get { return this.__GiftTypeLst; }
            set {
                Set(() => GiftTypeLst, ref __GiftTypeLst, value);
            }
        }

        private ObservableCollection<Option> __GiftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return this.__GiftReasonLst; }
            set {
                Set(() => GiftReasonLst, ref __GiftReasonLst, value);
            }
        }

        private ObservableCollection<Option> __ReceivedOptionLst;
        public ObservableCollection<Option> ReceivedOptionLst {
            get { return this.__ReceivedOptionLst; }
            set {
                Set(() => ReceivedOptionLst, ref __ReceivedOptionLst, value);
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        #endregion

        #region Function
        private string __GiftTypeKey = "";
        private string __statusKey = "";
        private string __deptCd = "";
        private string __reasonCd = "";
        private char __receivedKey = ' ';
        private string __serivceCouterKey = "";
        //private string __currencyKey = "";
        private DateTime? __fromDateKey;
        private DateTime? __toDateKey;
        private string __SearchAgentCodeIn = "";

        private async void LoadData() {
            IsBusy = true;
            try {

                //if (string.IsNullOrEmpty(__SearchAgentCodeIn)) {
                //    __SearchAgentCodeIn = SearchPanelVM.UcAgentCodeVM.AgentData == null ? "" : SearchPanelVM.UcAgentCodeVM.AgentData.wAgentCodeIn;
                //}

                GetGiftLstRt _rt = new GetGiftLstRt() {
                    pAgentCodeIn = __SearchAgentCodeIn,
                    pReqCounterRid = string.IsNullOrEmpty(__serivceCouterKey) ? 0 : Func.ConvertStringToInt64(__serivceCouterKey),
                    pType = __GiftTypeKey,
                    pDeptCd = __deptCd,
                    pDateFrom = __fromDateKey,
                    pDateTo = __toDateKey,
                    pReasonCd = __reasonCd,
                    pIsReceived = __receivedKey,
                    pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                    pLangCd = LoginInfo.wUsrSysLang,
                    pPageSize = UcPagerVM.PageSize,
                    pPageNum = UcPagerVM.PageNum,
                    bIp = LoginInfo.wCurrentIp
                };
                GetGiftLstRp _u = await __repository.GetGiftLstAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        GetGiftLstResult[] _lst = _u.wLst;

                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wUpdDt_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wUpdDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdByName_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wUpdByName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdByName).ToArray();
                            }

                        }

                        GiftLstData = new ObservableCollection<GetGiftLstResult>(_lst);
                        __UcPagerVM.RecordCount = GiftLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        //if (__spvm != null) {
                        //    __spvm.ShowShortSearchPanel();
                        //}

                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (GiftLstData != null)
                            GiftLstData.Clear();

                        __UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }
        private void LoadDepartment() {
            IsBusy = true;
            try {
                DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsAll);

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadServiceCounter() {
            IsBusy = true;
            try {
                ServiceCounterLst = new ObservableCollection<Option>();

                ServiceCounterLst.Add(new Option { Title = string.Empty, Key = "" });

                foreach (mServiceCounterModel _rec in SysInfo.mServiceCounter) {
                    ServiceCounterLst.Add(new Option { Title = _rec.wCode + " - " + _rec.wName, Key = _rec.RowID.ToString() });
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadCurrency() {
            IsBusy = true;
            try {
                CurrencyLst = new ObservableCollection<Option>();
                foreach (CurrencyModel _rec in SysInfo.CurrencyList) {
                    CurrencyLst.Add(new Option { Title = _rec.wCurrCode + " - " + (LoginInfo.wUsrSysLang == "en-gb" ? _rec.wEName : _rec.wCName), Key = _rec.wCurrCode });
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }


        private void LoadGiftType() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _GiftTypeLst = new ObservableCollection<Option>();
                _GiftTypeLst.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "GIFT_TYPE").ToList())
                        _GiftTypeLst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                GiftTypeLst = _GiftTypeLst;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }
        private void LoadGiftReason() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _GiftReasonLst = new ObservableCollection<Option>();
                _GiftReasonLst.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "GIFT_REASON").ToList())
                        _GiftReasonLst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                GiftReasonLst = _GiftReasonLst;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private void LoadReceivedOptionLst() {
            try {
                DataList<Option> _receivedOptionLst = new DataList<Option>();
                _receivedOptionLst.Add(new Option { Title = string.Empty, Key = " " });

                if (CRMYesNoOptionLst.Options != null && CRMYesNoOptionLst.Options.Count() > 0) {
                    foreach (Option _result in CRMYesNoOptionLst.Options)
                        _receivedOptionLst.Add(_result);
                }

                ReceivedOptionLst = _receivedOptionLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        private void LoadStatus() {
            IsBusy = true;
            try {
                ObservableCollection<Option> statusList = new ObservableCollection<Option>();
                statusList.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = statusList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        #endregion

        #region UC
        //Search Panel Binding
        //private SearchPanelViewModel __spvm;
        //public SearchPanelViewModel SearchPanelVM {
        //    get {
        //        if (__spvm == null) {

        //            __spvm = new SearchPanelViewModel(this.FunctionCd);
        //            __spvm.SearchPanelModel = new List<SearchPanelModel>();
        //            LoadCurrency();
        //            LoadServiceCounter();
        //            LoadDepartment();
        //            LoadGiftType();
        //            LoadGiftReason();
        //            LoadReceivedOptionLst();
        //            LoadStatus();

        //            __spvm.SearchPanelModel.Add(
        //              new SearchPanelModel {
        //                  pControl = SearchControl.AgentCode,
        //                  pVisibility = true,
        //                  pSeq = 1,
        //                  pParentPanel = ParentPanel.NormalPanel
        //              });

        //            __spvm.SearchPanelModel.Add(
        //              new SearchPanelModel {
        //                  pControl = SearchControl.UcList1,
        //                  pUcList_ItemListName = Lang.global_txtServiceCounter,
        //                  pVisibility = true,
        //                  pSeq = 2,
        //                  pParentPanel = ParentPanel.NormalPanel,
        //                  pUcList_ItemList = ServiceCounterLst.ToList(),
        //                  pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
        //                  pUcList_ShowType = UcListShowType.ComboBox
        //              });

        //            __spvm.SearchPanelModel.Add(
        //              new SearchPanelModel {
        //                  pControl = SearchControl.UcList2,
        //                  pUcList_ItemListName = Lang.wGiftType,
        //                  pVisibility = true,
        //                  pSeq = 3,
        //                  pParentPanel = ParentPanel.NormalPanel,
        //                  pUcList_ItemList = GiftTypeLst.ToList(),
        //                  pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
        //                  pUcList_ShowType = UcListShowType.ComboBox
        //              });

        //            __spvm.SearchPanelModel.Add(
        //              new SearchPanelModel {
        //                  pControl = SearchControl.UcList3,
        //                  pUcList_ItemListName = Lang.wDepartment,
        //                  pVisibility = true,
        //                  pSeq = 4,
        //                  pParentPanel = ParentPanel.NormalPanel,
        //                  pUcList_ItemList = DepartmentLst.ToList(),
        //                  pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
        //                  pUcList_ShowType = UcListShowType.ComboBox
        //              });

        //            __spvm.SearchPanelModel.Add(
        //                new SearchPanelModel {
        //                    pControl = SearchControl.DateTimePeriod,
        //                    pSeq = 5,
        //                    pVisibility = true,
        //                    pParentPanel = ParentPanel.NormalPanel,
        //                    pDatePeriod_txtDatePeriod = Lang.wDate,
        //                    pDatePeriod_IsShowDateShift = false,
        //                    pDatePeriod_IsShowTime = false
        //                });

        //            __spvm.SearchPanelModel.Add(
        //             new SearchPanelModel {
        //                 pControl = SearchControl.UcList4,
        //                 pSeq = 6,
        //                 pVisibility = true,
        //                 pParentPanel = ParentPanel.NormalPanel,
        //                 pUcList_ItemListName = Lang.txtGiftReason,
        //                 pUcList_ItemList = GiftReasonLst.ToList(),
        //                 pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
        //                 pUcList_ShowType = UcListShowType.ComboBox
        //             });


        //            __spvm.SearchPanelModel.Add(
        //           new SearchPanelModel {
        //               pControl = SearchControl.UcList5,
        //               pSeq = 7,
        //               pVisibility = true,
        //               pParentPanel = ParentPanel.NormalPanel,
        //               pUcList_ItemListName = Lang.wIsReceived,
        //               pUcList_ItemList = ReceivedOptionLst.ToList(),
        //               pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
        //               pUcList_ShowType = UcListShowType.ComboBox
        //           });

        //            __spvm.SearchPanelModel.Add(
        //              new SearchPanelModel {
        //                  pControl = SearchControl.UcList6,
        //                  pSeq = 8,
        //                  pVisibility = true,
        //                  pParentPanel = ParentPanel.NormalPanel,
        //                  pUcList_ItemListName = Lang.wStatus,
        //                  pUcList_ItemList = StatusLst.ToList(),
        //                  pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
        //                  pUcList_ShowType = UcListShowType.ComboBox
        //              });

        //        }
        //        return __spvm;
        //    }
        //}

        #endregion

        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    //  if (SearchStr_Org != __spvm.GetSearchStr()) {
                    //    Run_Base_Command(CommandLst.SearchCommand);
                    // } else {
                    LoadData();
                    //  }

                    break;
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadData();
        }

        #endregion
    }
}
