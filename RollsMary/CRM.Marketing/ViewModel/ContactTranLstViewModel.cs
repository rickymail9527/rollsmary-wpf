using CRM.Marketing.MarketingService;
using CRM.Marketing.Service;
using CRM.Marketing.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace CRM.Marketing.ViewModel {
    public class ContactTranLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ContactTranLstViewModel>(TypeKey);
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
                    __UcPagerVM.PageSize = 100;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        public ContactTranLstViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRM_CONTACTTRANLST;
            ModuleTitle = "CRM_CONTACTTRANLST";
            TitleName = Lang.typeCRM_CONTACTTRANLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {

            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);

            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        #region Command
        public override void Run_ResetCommand() {
            __spvm?.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            SearchStr_Org = __spvm.GetSearchStr();
            __contactCategoryKey = __spvm.UcList1VM.Key;
            __statusKey = __spvm.UcList2VM.Key;
            __deptCd = __spvm.UcList3VM.Key;
            __updByNameKey = __spvm.wText1;
            __agentCodeInKey = __spvm.UcAgentCodeVM.wAgentCodeIn;
            __UcPagerVM.PageNum = 1;

            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = ContactTranLstData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.CRM_CONTACTTRANDTL };
            CreatePopup(typeof(ContactTranDtlView), "", _param, true, ActionType.UPDATE);
            Run_Base_Command(CommandLst.SearchCommand);
        }
        public override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;
                this.LoadData(1, int.MaxValue);
                if (ContactTranLstData?.Count() > 0)
                    ExportToExcel.ExportFromListView<GetContactTranLstResult>(pListView as System.Windows.Controls.ListView, ContactTranLstData);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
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
            GetContactTranLstResult _rec = pRecord as GetContactTranLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CORPEVENTLST, bRowID = (pRecord as GetContactTranLstResult).RowID };
            CreatePopup(typeof(ContactTranDtlView), "", _param, true, _param.bActionType);
            LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
        }

        #endregion


        #endregion

        //Grid Command


        #region Data Binding
        private ObservableCollection<GetContactTranLstResult> __ContactTranLstData;
        public ObservableCollection<GetContactTranLstResult> ContactTranLstData {
            get { return __ContactTranLstData; }
            set { Set(() => ContactTranLstData, ref __ContactTranLstData, value); }
        }

        private ObservableCollection<Option> __DepartmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this.__DepartmentLst; }
            set {
                Set(() => DepartmentLst, ref __DepartmentLst, value);
            }
        }

        private ObservableCollection<Option> __ContactCategoryLst;
        public ObservableCollection<Option> ContactCategoryLst {
            get { return this.__ContactCategoryLst; }
            set {
                Set(() => ContactCategoryLst, ref __ContactCategoryLst, value);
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
        private string __contactCategoryKey = "";
        private string __statusKey = "";
        private string __deptCd = "";
        private string __updByNameKey = "";
        private string __agentCodeInKey = string.Empty;
        private async void LoadData(int pageNum, int pageSize) {
            IsBusy = true;
            try {

                GetContactTranLstRt _rt = new GetContactTranLstRt() {
                    pDeptCd = __deptCd,
                    pCategoryCd = __contactCategoryKey,
                    pFromDateTime = (__spvm.UcDateTimePeriod2VM != null) ? __spvm.UcDateTimePeriod2VM.wFmDate : null,
                    pToDateTime = (__spvm.UcDateTimePeriod2VM != null) ? __spvm.UcDateTimePeriod2VM.wToDate : null,
                    pContactStatus = __statusKey,
                    pUpdBy = __updByNameKey,
                    pUsrRid = SearchPanelVM.UcStaffVM.wRowId,
                    pAgentCodeIn = __agentCodeInKey,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageSize = pageSize,
                    bPageNum = pageNum,
                    bIp = LoginInfo.wCurrentIp

                };
                GetContactTranLstRp _u = await __repository.GetContactTranLstAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        GetContactTranLstResult[] _lst = _u.wLst;

                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wRefNo_Desc|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wRefNo).ToArray();
                            } else if (_sort.IndexOf("|wRefNo_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRefNo).ToArray();
                            } else if (_sort.IndexOf("|wContactTypeName_Desc|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wContactTypeName).ToArray();
                            } else if (_sort.IndexOf("|wContactTypeName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wContactTypeName).ToArray();
                            } else if (_sort.IndexOf("|wDateFrom_Desc|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wDateFrom).ToArray();
                            } else if (_sort.IndexOf("|wDateFrom|") == 0) {
                                _lst = _lst.OrderBy(s => s.wDateFrom).ToArray();
                            } else if (_sort.IndexOf("|wDateTo_Desc|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wDateTo).ToArray();
                            } else if (_sort.IndexOf("|wDateTo|") == 0) {
                                _lst = _lst.OrderBy(s => s.wDateTo).ToArray();
                            } else if (_sort.IndexOf("|wLocation_Desc|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wLocation).ToArray();
                            } else if (_sort.IndexOf("|wLocation|") == 0) {
                                _lst = _lst.OrderBy(s => s.wLocation).ToArray();
                            } else if (_sort.IndexOf("|wContactStatus_Desc|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wLocation).ToArray();
                            } else if (_sort.IndexOf("|wContactStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wContactStatus).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wUpdDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdByName_DESC|") == 0) {
                                _lst = _lst.OrderByDescending(s => s.wUpdByName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdByName).ToArray();
                            }

                        }

                        ContactTranLstData = new ObservableCollection<GetContactTranLstResult>(_lst);
                        __UcPagerVM.RecordCount = ContactTranLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }

                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (ContactTranLstData != null)
                            ContactTranLstData.Clear();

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
                var _departmentLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty } };
                _departmentLst.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCRMCode?.Select(item => new Option { Key = item.Key, Title = item.Title }));
                DepartmentLst = _departmentLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadContactCategory() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _contactCategoryLst = new ObservableCollection<Option>();
                _contactCategoryLst.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "CONTACT_CATEGORY").ToList())
                        _contactCategoryLst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                ContactCategoryLst = _contactCategoryLst;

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
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "CONTACT_TRAN_STATUS").ToList())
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
                    LoadContactCategory();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList1,
                          pUcList_ItemListName = Lang.wCategoryName,
                          pVisibility = true,
                          pSeq = 2,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemList = ContactCategoryLst.ToList(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox
                      });
                    __spvm.SearchPanelModel.Add(
                     new SearchPanelModel {
                         pControl = SearchControl.UcList2,
                         pUcList_ItemListName = Lang.wStatus,
                         pVisibility = true,
                         pSeq = 3,
                         pParentPanel = ParentPanel.NormalPanel,
                         pUcList_ItemList = __statusLst.ToList(),
                         pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                         pUcList_ShowType = UcListShowType.ComboBox
                     });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod2,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDatePeriod_txtDatePeriod = Lang.wDate,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text1,
                        pSeq = 5,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.wUpdByName
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.AgentCode,
                        pSeq = 6,
                        pVisibility = true,
                        pAgentCode_Text = Lang.global_txtAgent
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList3,
                        pSeq = 7,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = DepartmentLst.ToList(),
                        pUcList_ItemListName = Lang.txtQueryDeptFollwedCd,
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UsrId,
                        pSeq = 8,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    __spvm.UcAgentCodeVM.IsPopup = false;
                    __spvm.UcAgentCodeVM.IsShowAgentRemark = false;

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
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
                    }

                    break;
            }
        }

        #endregion
    }
}
