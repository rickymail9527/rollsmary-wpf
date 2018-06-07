using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class CRMContactTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMContactTranLstViewModel>(TypeKey);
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
                    __UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        public CRMContactTranLstViewModel(IMarketingRepository pRepository) {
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
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            wAgentCodeIn = ParamIn.bAgentCodeIn;
            LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        #region Command

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bRowID = 0, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.CRM_CONTACTTRANDTL };
            CreatePopup("CRM.Marketing.dll", "CRM.Marketing.View.ContactTranDtlView", "MEMBERCARD_RTN", _param, true, ActionType.EDIT, true, false);
            LoadData();
        }
        #endregion

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        private string _wAgentCodeIn;
        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set { Set(() => wAgentCodeIn, ref _wAgentCodeIn, value); }
        }

        private string _wDeptCd;
        public string wDeptCd {
            get { return _wDeptCd; }
            set { Set(() => wDeptCd, ref _wDeptCd, value); }
        }

        private string _wCategoryCd;
        public string wCategoryCd {
            get { return _wCategoryCd; }
            set { Set(() => wCategoryCd, ref _wCategoryCd, value); }
        }

        private string _wContactStatus;
        public string wContactStatus {
            get { return _wContactStatus; }
            set { Set(() => wContactStatus, ref _wContactStatus, value); }
        }
        private DateTime? _wFromDateTime;
        public DateTime? wFromDateTime {
            get { return _wFromDateTime; }
            set { Set(() => wFromDateTime, ref _wFromDateTime, value); }
        }

        private DateTime? _wToDateTime;
        public DateTime? wToDateTime {
            get { return _wToDateTime; }
            set { Set(() => wToDateTime, ref _wToDateTime, value); }
        }

        private string _wLangCd;
        public string wLangCd {
            get { return _wLangCd; }
            set { Set(() => wLangCd, ref _wLangCd, value); }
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
            GetCRMContactTranLstResult _rec = pRecord as GetCRMContactTranLstResult;
            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CORPEVENTLST, bRowID = (pRecord as GetCRMContactTranLstResult).RowID };
            CreatePopup("CRM.Marketing.dll", "CRM.Marketing.View.ContactTranDtlView", "MEMBERCARD_RTN", _param, true, ActionType.EDIT, true, false);
            LoadData();
        }

        #endregion


        #endregion

        //Grid Command


        #region Data Binding
        private ObservableCollection<GetCRMContactTranLstResult> __ContactTranLstData;
        public ObservableCollection<GetCRMContactTranLstResult> ContactTranLstData {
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

        private async void LoadData() {
            IsBusy = true;
            try {

                GetCRMContactTranLstRt _rt = new GetCRMContactTranLstRt() {
                    pAgentCodeIn = wAgentCodeIn,
                    pDeptCd = wDeptCd,
                    pCategoryCd = wCategoryCd,
                    pFromDateTime = wFromDateTime,
                    pToDateTime = wToDateTime,
                    pContactStatus = wContactStatus,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageSize = __UcPagerVM.PageSize,
                    bPageNum = __UcPagerVM.PageNum,
                    bIp = LoginInfo.wCurrentIp

                };
                GetCRMContactTranLstRp _u = await __repository.GetCRMContactTranLstAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        GetCRMContactTranLstResult[] _lst = _u.wLst;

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

                        ContactTranLstData = new ObservableCollection<GetCRMContactTranLstResult>(_lst);
                        __UcPagerVM.RecordCount = ContactTranLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;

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
                DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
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
