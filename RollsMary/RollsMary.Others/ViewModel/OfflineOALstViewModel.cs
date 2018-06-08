using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Others.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Others.ViewModel {

    public class OfflineOALstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= __UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OfflineOALstViewModel>(TypeKey);
        }

        #region Private Properties
        private ICommand __editGrid;
        private DataList<GetOfflineOALstResult> __offlineOALstData;
        private string __oaRefNo;
        private string __refNo;
        private IOthersRepository __repository;
        private SearchPanelViewModel __spvm;
        private UcPagerViewModel __UcPagerVM;
        private GetOfflineOALstResult __selectedOfflineOAData;
        #endregion Private Properties

        #region Constructor
        public OfflineOALstViewModel(IOthersRepository pRepository) {
            __repository = pRepository;
        }

        #endregion Constructor

        #region getters and setters
        public DataList<GetOfflineOALstResult> OfflineOALstData {
            get { return __offlineOALstData; }
            set { Set(() => OfflineOALstData, ref __offlineOALstData, value); }
        }

        public GetOfflineOALstResult SelectedOfflineOAData {
            get { return __selectedOfflineOAData; }
            set {
                Set(() => SelectedOfflineOAData, ref __selectedOfflineOAData, value);
                RaisePropertyChanged("SelectedOfflineOADataForDisplay");
                RaisePropertyChanged("IsShowSelectedOfflineOA");
            }
        }

        public List<GetOfflineOALstResult> SelectedOfflineOADataForDisplay {
            get { return new List<GetOfflineOALstResult>() { SelectedOfflineOAData }; }
            set { }
        }

        public bool IsShowSelectedOfflineOA {
            get { return SelectedOfflineOAData != null && SelectedOfflineOAData.wStatus == 'P'; }
            set { }
        }

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pName = "pOARefNo",
                        pControl = SearchControl.Text1,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.txtOARefNo
                    });

                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pName = "pRefNo",
                        pControl = SearchControl.Text2,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.global_txtRefNo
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
                    __UcPagerVM.PropertyChanged += __UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        private void __UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }

        #endregion getters and setters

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
            GetOfflineOALstResult _rec = pRecord as GetOfflineOALstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.OFFLINEOALST, bRowID = _rec.RowID };
            CreatePopup(typeof(OfflineOADtlView), "", _param, true, _param.bActionType);
            LoadData();
        }

        #endregion Grid Command

        #region Public Function
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.OFFLINEOALST };
            CreatePopup(typeof(OfflineOADtlView), "", _param, true, ActionType.INSERT);
            LoadData();
            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __oaRefNo = string.Empty;
            __refNo = string.Empty;
            LoadData();
            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            __oaRefNo = __spvm.wText1;
            __refNo = __spvm.wText2;
            __UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.OFFLINEOALST;
            ModuleTitle = Lang.typeOfflineOALST_Core;
            TitleName = Lang.typeOfflineOALST_Core;
            base.Set_ViewModel();
        }

        #endregion Public Function

        #region Private Function
        private async void LoadData() {
            IsBusy = true;
            try {
                GetOfflineOALstRt _rt = new GetOfflineOALstRt() {
                    pRowID = 0,
                    pStatus = null,
                    pOARefNo = __oaRefNo,
                    pRefNo = __refNo,
                    pUpdDt = DateTime.MinValue,
                    pBatchID = 0,
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize
                };
                GetOfflineOALstRp _u = await __repository.GetOfflineOALstAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        OfflineOALstData = new DataList<GetOfflineOALstResult>(_u.wLst);
                        __UcPagerVM.RecordCount = OfflineOALstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;

                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (OfflineOALstData != null)
                            OfflineOALstData.Clear();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        #endregion Private Function
    }
}