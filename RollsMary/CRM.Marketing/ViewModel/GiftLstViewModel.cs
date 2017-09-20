using CRM.Marketing.MarketingService;
using CRM.Marketing.Service;
using CRM.Marketing.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace CRM.Marketing.ViewModel {
    public class GiftLstViewModel : ViewModelBase {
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

            LoadData();

            base.Preload();
        }

        #region Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __GiftTypeKey = "";
            __statusKey = "";
            LoadData();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            __GiftTypeKey = __spvm.UcList1VM.Key;
            __statusKey = __spvm.UcList2VM.Key;
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = GiftLstData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.CRM_GIFTDTL };
            CreatePopup(typeof(GiftDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();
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
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CORPEVENTLST, bRowID = (pRecord as GetGiftLstResult).RowID };
            CreatePopup(typeof(GiftDtlView), "", _param, true, _param.bActionType);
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
            get { return this.__GiftTypeLst; }
            set {
                Set(() => DepartmentLst, ref _DepartmentLst, value);
            }
        }

        private ObservableCollection<Option> __GiftTypeLst;
        public ObservableCollection<Option> GiftTypeLst {
            get { return this.__GiftTypeLst; }
            set {
                Set(() => GiftTypeLst, ref __GiftTypeLst, value);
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
        private async void LoadData() {
            IsBusy = true;
            try {

                GetGiftLstRt _rt = new GetGiftLstRt() {
                    pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.AgentData == null ? "" : SearchPanelVM.UcAgentCodeVM.AgentData.wAgentCodeIn,
                    pReqCounterRid = 0,//SearchPanelVM.UcCompanyVM.wCompNo,
                    pDeptCd = __deptCd,
                    pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageSize = UcPagerVM.PageSize,
                    bPageNum = UcPagerVM.PageNum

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
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }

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
                DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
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
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {

                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadDepartment();
                    LoadGiftType();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.AgentCode,
                          pVisibility = true,
                          pSeq = 1,
                          pParentPanel = ParentPanel.NormalPanel
                      });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.Company,
                          pVisibility = true,
                          pSeq = 2,
                          pParentPanel = ParentPanel.NormalPanel
                      });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList1,
                          pUcList_ItemListName = Lang.wGiftType,
                          pVisibility = true,
                          pSeq = 3,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemList = GiftTypeLst.ToList(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox
                      });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList2,
                          pUcList_ItemListName = Lang.wDepartment,
                          pVisibility = true,
                          pSeq = 4,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemList = DepartmentLst.ToList(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox
                      });

                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod2,
                        pSeq = 5, pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDatePeriod_txtDatePeriod = Lang.wDate,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false
                    });

                }
                return __spvm;
            }
        }

        #endregion

        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }
       
        #endregion
    }
}
