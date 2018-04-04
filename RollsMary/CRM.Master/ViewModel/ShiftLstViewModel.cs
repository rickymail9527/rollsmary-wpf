using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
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
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    class ShiftLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShiftLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #region Constructor
        public ShiftLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region private properties
        private IMasterRepository __repository;
        private UcPagerViewModel __UcPagerVM;
        private SearchPanelViewModel __spvm;
        private ObservableCollection<Option> __statusLst;
        private ObservableCollection<GetShiftDetails_MasterResult> __shiftResultData;
        private ICommand __editShift;
        private ICommand __removeShift;
        #endregion private properties

        #region Public properties
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    // __UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }
        public ObservableCollection<GetShiftDetails_MasterResult> ShiftResultData {
            get { return __shiftResultData; }
            set { Set(() => ShiftResultData, ref __shiftResultData, value); }
        }
        #endregion

        #region Public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SHIFTLST;
            ModuleTitle = "SHIFTLST";
            TitleName = Lang.typeSHOWTICKETLST_Core;
            base.Set_ViewModel();

        }
        public override void Preload() {
            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //LoadShiftData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }
        #endregion

        #region Command
        #region Search Command
        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }
        public override void Run_SearchCommand() {
            SearchStr_Org = __spvm.GetSearchStr();
            __UcPagerVM.PageNum = 1;
            //LoadShiftData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }
        #endregion
        #region Add Command
        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = ShiftResultData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.SHIFTDTL };
            CreatePopup(typeof(ShiftDtlView), "", _param, true, ActionType.UPDATE);
            Run_Base_Command(CommandLst.SearchCommand);
        }
        #endregion
        #region Edit Command
        public ICommand editShift {
            get {
                if (__editShift == null) {
                    __editShift = new RelayCommand<object>((param) => EditShift(param));
                }
                return __editShift;
            }
        }
        private void EditShift(object pRecord) {
            GetShiftDetails_MasterResult _result = pRecord as GetShiftDetails_MasterResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.SHIFTDTL };
            CreatePopup(typeof(ShiftDtlView), "", _param, true, ActionType.UPDATE);
            LoadShiftData();
        }
        #endregion
        #region Remove Command
        public ICommand removeShift {
            get {
                if (__removeShift == null)
                    __removeShift = new RelayCommand<object>((param) => RemoveShift(param));
                return __removeShift;
            }
        }
        private void RemoveShift(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private void OnDeleteData(GetShiftDetails_MasterResult pRecord) {
            IsBusy = true;
            try {
                GetShiftDetails_MasterResult result = pRecord;
                List<SetShiftDetailsResult> list = new List<SetShiftDetailsResult>();
                list.Add(
                    new SetShiftDetailsResult {
                        RowID = result.RowID,
                        wStatus = 'A',
                        wCrtDt = result.wCrtDt,
                        wUpdDt = DateTime.Now,
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetShiftDetailsRt rt = new SetShiftDetailsRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                var _rp = __repository.SetShiftDetails(rt, ActionType.DELETE);
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Shift Delete", _rp.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Shift Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadShiftData();
        }

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetShiftDetails_MasterResult);
        }
        #endregion


        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            LoadShiftData();
            LoadStatus();
            base.Run_ResetCommand();
            base.Run_ResetCommand();
        }
        #endregion
        #endregion Command

        #region private Function
        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private async void LoadShiftData() {
            IsBusy = true;
            try {
                GetShiftDetailsRt _rt = new GetShiftDetailsRt() {
                    pStatus = string.IsNullOrWhiteSpace(__spvm.UcList1VM.Key) ? ' ' : __spvm.UcList1VM.Key.ToCharArray()[0],
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize,
                    pwLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetShiftDetailsRp _u = await __repository.GetShiftDetailsAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetShiftDetails_MasterResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wUpdDtFrom_DESC|") == 0) {//wRouteFrom
                                _lst = _lst.OrderByDescending(s => s.wUpdDt).ToArray();
                            }
                        }
                        ShiftResultData = new ObservableCollection<GetShiftDetails_MasterResult>(_lst);
                        __UcPagerVM.RecordCount = ShiftResultData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (ShiftResultData != null)
                            ShiftResultData.Clear();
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
        #endregion

        #region UC      
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();
                    LoadStatus();
                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList1,
                           pUcList_ItemListName = Lang.wStatus,
                           pVisibility = true,
                           pSeq = 1,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = StatusLst.ToList(),
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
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
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadShiftData();
                    }

                    break;
            }
        }

        #endregion

    }
}

