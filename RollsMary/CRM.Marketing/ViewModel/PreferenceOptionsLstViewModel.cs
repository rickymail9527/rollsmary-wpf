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
using System.Linq;
using System.Windows.Input;

namespace CRM.Marketing.ViewModel {

    public class PreferenceOptionsLstViewModel : ViewModelBase {
        /// <summary>
        /// Cleanup Action
        /// </summary>
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PreferenceOptionsLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region Private Properties

        private ICommand __editGrid;
        private string __preferenceCd = "";
        private string __statusKey = "";
        private DataList<GetPreferenceOptionsLstResult> __PreferenceOptionsData;
        private IMarketingRepository __repository;
        private DataList<Option> __statusLst;
        private DataList<Option> __preferenceCdLst;
        private SearchPanelViewModel __spvm;
        private UcPagerViewModel __UcPagerVM;

        #endregion Private Properties

        #region Public Properties

        public PreferenceOptionsLstViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
        }

        public DataList<GetPreferenceOptionsLstResult> PreferenceOptionsData {
            get { return __PreferenceOptionsData; }
            set { Set(() => PreferenceOptionsData, ref __PreferenceOptionsData, value); }
        }

        public DataList<Option> StatusLst {
            get { return this.__statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        public DataList<Option> PreferenceCdLst {
            get { return __preferenceCdLst; }
            set { Set(() => PreferenceCdLst, ref __preferenceCdLst, value); }
        }

        #endregion Public Properties

        #region Grid Command

        public ICommand editGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return __editGrid;
            }
        }

        private void EditData(object pRecord) {
            GetPreferenceOptionsLstResult _rec = pRecord as GetPreferenceOptionsLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PREFERENCEOPTIONSLST, bRowID = (pRecord as GetPreferenceOptionsLstResult).RowID };
            CreatePopup(typeof(PreferenceOptionsDtlView), "", _param, true, _param.bActionType);
            LoadData();
        }

        #endregion Grid Command

        #region UC

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadStatus();
                    LoadPreferenceCd();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.txtPreferenceCd_Filter,
                            pUcList_ItemList = PreferenceCdLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList2,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.wStatus,
                            pUcList_ItemList = StatusLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });
                }
                return __spvm;
            }
        }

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

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }

                    break;
            }
        }

        #endregion UC

        #region Command

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            __preferenceCd = "";
            __statusKey = "";
            LoadData();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = PreferenceOptionsData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PREFERENCEOPTIONSLST };
            CreatePopup(typeof(PreferenceOptionsDtlView), "", _param, true, ActionType.INSERT);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            SearchStr_Org = __spvm.GetSearchStr();
            __preferenceCd = __spvm.UcList1VM.Key;
            __statusKey = __spvm.UcList2VM.Key;
            __UcPagerVM.PageNum = 1;
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        #endregion Command

        #region Function

        public override void Preload() {
            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);

            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PREFERENCEOPTIONSLST;
            ModuleTitle = "PREFERENCEOPTIONSLST";
            TitleName = Lang.typeCRM_PreferenceOptionsLST_Core;
            base.Set_ViewModel();
        }

        private void LoadData() {
            IsBusy = true;
            try {
                GetPreferenceOptionsLstRt _rt = new GetPreferenceOptionsLstRt() {
                    pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                    pPreferenceCd = __preferenceCd,
                    pLangCd = LoginInfo.wUsrSysLang,
                    pPageNum = __UcPagerVM.PageNum,
                    pPageSize = __UcPagerVM.PageSize,
                    bIp = LoginInfo.wCurrentIp
                };
                GetPreferenceOptionsLstRp _u = __repository.GetPreferenceOptionsLst(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetPreferenceOptionsLstResult[] _lst = _u.wLst;
                        PreferenceOptionsData = new DataList<GetPreferenceOptionsLstResult>(_lst);
                        __UcPagerVM.RecordCount = PreferenceOptionsData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;

                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (PreferenceOptionsData != null)
                            PreferenceOptionsData.Clear();

                        __UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                DataList<Option> _statusList = new DataList<Option>();
                _statusList.Add(new Option { Title = Lang.txtAll, Key = "" });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        _statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = _statusList;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadPreferenceCd() {
            DataList<Option> _preferenceCdList = new DataList<Option>();
            try {
                GetPreferenceOptionsLstRt _rt = new GetPreferenceOptionsLstRt() {
                    pStatus = ' ',
                    pPreferenceCd = "",
                    pLangCd = LoginInfo.wUsrSysLang,
                    pPageNum = 1,
                    pPageSize = Int32.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                GetPreferenceOptionsLstRp _u = __repository.GetPreferenceOptionsLst(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetPreferenceOptionsLstResult[] _lst = _u.wLst;

                        _preferenceCdList.Add(new Option { Title = Lang.txtAll, Key = "" });
                        foreach (Option _preferenceCd in _lst.Select(obj => new Option() { Key = obj.wPreferenceCd, Title = obj.wPreferenceCName }).Distinct().OrderBy(obj => obj.Key))
                            _preferenceCdList.Add(_preferenceCd);

                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                PreferenceCdLst = _preferenceCdList;
            }
        }

        #endregion Function
    }
}