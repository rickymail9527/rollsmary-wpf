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
    class ShiftHandoverLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShiftHandoverLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #region constructor
        public ShiftHandoverLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region private properties
        private IMasterRepository __repository;
        private UcPagerViewModel __UcPagerVM;
        private ObservableCollection<Option> __statusLst;
        private SearchPanelViewModel __spvm;
        private ObservableCollection<GetShiftHandoverResult> __shiftHandoverResultData;
        private ICommand __removeShiftHandover;
        private ICommand _editShiftHandover;
        #endregion private properties

        #region Public properties
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    //__UcPagerVM.PageSize = 999;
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
        public ICommand editShiftHandover {
            get {
                if (_editShiftHandover == null) {
                    _editShiftHandover = new RelayCommand<object>((param) => EditShiftHandover(param));
                }
                return _editShiftHandover;
            }
        }
        public ICommand removeShiftHandover {
            get {
                if (__removeShiftHandover == null)
                    __removeShiftHandover = new RelayCommand<object>((param) => RemoveShiftHandover(param));
                return __removeShiftHandover;
            }
        }
        public ObservableCollection<GetShiftHandoverResult> ShiftHandoverResultData {
            get { return __shiftHandoverResultData; }
            set { Set(() => ShiftHandoverResultData, ref __shiftHandoverResultData, value); }
        }

        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SHIFTHANDOVERLST;
            ModuleTitle = "SHIFTHANDOVERLST";
            TitleName = Lang.typeSHIFTHANDOVERLST_Core;
            base.Set_ViewModel();

        }
        public override void Preload() {
            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            LoadShiftHandoverData();
            base.Preload();
        }
        #endregion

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
        private async void LoadShiftHandoverData() {
            IsBusy = true;
            try {
                GetShiftHandoverRt _rt = new GetShiftHandoverRt() {
                    pwStatus = string.IsNullOrWhiteSpace(__spvm.UcList1VM.Key) ? ' ' : __spvm.UcList1VM.Key.ToCharArray()[0],
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize,
                    pwLangCd = LoginInfo.wUsrSysLang,

                };
                GetShiftHandoverRp _u = await __repository.GetShiftHandoverAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetShiftHandoverResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wUpdDtFrom_DESC|") == 0) {//wRouteFrom
                                _lst = _lst.OrderByDescending(s => s.wUpdDt).ToArray();
                            }
                        }
                        ShiftHandoverResultData = new ObservableCollection<GetShiftHandoverResult>(_lst);
                        __UcPagerVM.RecordCount = ShiftHandoverResultData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (ShiftHandoverResultData != null)
                            ShiftHandoverResultData.Clear();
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

        #region Commands

        #region search
        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }
        public override void Run_SearchCommand() {
            LoadShiftHandoverData();
            base.Run_SearchCommand();
        }
        #endregion

        #region Add
        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = ShiftHandoverResultData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.SHIFTHANDOVERDTL };
            CreatePopup(typeof(ShiftHandoverDtlView), "", _param, true, ActionType.UPDATE);
            LoadShiftHandoverData();
            base.Run_AddCommand();
        }
        #endregion

        #region EditShiftHandover
        private void EditShiftHandover(object pRecord) {
            GetShiftHandoverResult _result = pRecord as GetShiftHandoverResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.SHIFTHANDOVERDTL };
            CreatePopup(typeof(ShiftHandoverDtlView), "", _param, true, ActionType.UPDATE);
            LoadShiftHandoverData();
        }
        #endregion

        #region Remove Command
        private void RemoveShiftHandover(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private void OnDeleteData(GetShiftHandoverResult pRecord) {
            IsBusy = true;
            try {
                GetShiftHandoverResult result = pRecord;
                List<SetShiftHandoverDetailsResult> list = new List<SetShiftHandoverDetailsResult>();
                list.Add(
                    new SetShiftHandoverDetailsResult {
                        RowID = result.RowID,
                        wCounterRid = result.wCounterRid,
                        wShiftRid = result.wShiftRid,
                        wDepartment = result.wDepartment,
                        wRemark = string.IsNullOrEmpty(result.wRemark) ? "" : result.wRemark,
                        wShiftDt = result.wShiftDt,
                        wStatus = 'A',
                        wCrtBy = result.wCrtBy,
                        wCrtDt = result.wCrtDt,
                        wUpdDt = DateTime.Now,
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetShiftHandoverDetailsRt rt = new SetShiftHandoverDetailsRt();
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                __repository.SetShiftHandoverDetails(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Show Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadShiftHandoverData();
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetShiftHandoverResult);
        }
        #endregion


        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            LoadShiftHandoverData();
            LoadStatus();
            base.Run_ResetCommand();
        }
        #endregion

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
                    LoadShiftHandoverData();
                    break;
            }
        }
       
        #endregion
    }
}
