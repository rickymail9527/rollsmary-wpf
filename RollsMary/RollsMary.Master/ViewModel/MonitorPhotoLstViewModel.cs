using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {

    public class MonitorPhotoLstViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MonitorPhotoLstViewModel>(TypeKey);
        }

        #region properties

        private IMasterRepository __repository;

        #endregion properties

        #region constructor

        public MonitorPhotoLstViewModel() {
            __repository = new MasterRepository();
        }

        #endregion constructor

        #region getter and setter

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Company,
                        pSeq = 1,
                        pVisibility = true,
                        pCompIsShowAllLocation = false,
                        pCompIsShowCurrCode = false,
                        pCompIsShowComp = false,
                        pCompIsShowLocation = false,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private ObservableCollection<GetDocumentLstResult> _PhotoLst;
        public ObservableCollection<GetDocumentLstResult> PhotoLst { get { return _PhotoLst; } set { Set(() => PhotoLst, ref _PhotoLst, value); } }

        #endregion getter and setter

        #region ICommand

        private ICommand _DelCommand;
        public ICommand DelCommand {
            get {
                return _DelCommand ?? new RelayCommand<object>(OnDelCommand);
            }
        }

        private ICommand _EditCommand;
        public ICommand EditCommand {
            get {
                return _EditCommand ?? new RelayCommand<object>(OnEditCommand);
            }
        }

        #endregion

        #region public functions

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.MONITORPHOTOLST;
            this.TitleName = Lang.typeMonitorPhotoLst_Core;
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            object _data = pParam.bData as object;
            OnDeleteData(_data);
        }

        public override void Run_AddCommand() {
            CreatePopup(typeof(MonitorPhotoDtlView), "",
                new ModelBase() {
                    bFunctionCd = ViewModelCode.MONITORPHOTODTL,
                    bRowID = -1,
                    bActionType = ActionType.INSERT
                },
                true, ActionType.INSERT
                );
            base.Run_AddCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success)
                //LoadData();
                Run_Base_Command(CommandLst.SearchCommand);
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            //LoadData();
            _UcPagerVM.PageNum = 1;
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetDocumentLstResult>(pListView);
        //}


        #endregion public functions

        #region private functions

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
                default:
                    break;
            }
        }

        private async void LoadData() {
            IsBusy = true;
            try {
                GetDocumentLstRt _rt = new GetDocumentLstRt() {
                    pCompNo = _spvm.UcCompanyVM.SelectedCompany == null ? 0 : _spvm.UcCompanyVM.SelectedCompany.wCompNo,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize
                };
                GetDocumentLstRp _rp = await __repository.GetDocumentLst(_rt);
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    PhotoLst = new ObservableCollection<GetDocumentLstResult>(_rp.wLst);
                    UcPagerVM.RecordCount = PhotoLst.FirstOrDefault().wCnt ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    if (PhotoLst != null)
                        PhotoLst.Clear();
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    UcPagerVM.RecordCount = 0;
                }
            } finally {
                IsBusy = false;
            }
        }

        private void OnDelCommand(object obj) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.msgAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = obj, bActionType = ActionType.DELETE }, "MONITORPHOTODTL");
            }
        }

        private async void OnDeleteData(object obj) {
            IsBusy = true;
            try {
                GetDocumentLstResult _data = obj as GetDocumentLstResult;
                GetDocumentByIdResult _des = new GetDocumentByIdResult();
                _des = _data.CastWithPropertyNames<GetDocumentByIdResult>();
                SetDocumentRt _rt = new SetDocumentRt() {
                    pDocumentModel = new GetDocumentByIdResult[] { _des },
                    bActionType = 'D'
                };
                SetBaseRp _u = await __repository.SetDocument(_rt);
                if (_u.msg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                } else {
                    LoadData();
                }
            } finally {
                IsBusy = false;
            }
        }

        private void OnEditCommand(object obj) {
            GetDocumentLstResult _data = obj as GetDocumentLstResult;
            CreatePopup(typeof(MonitorPhotoDtlView), "",
               new ModelBase() {
                   bFunctionCd = ViewModelCode.MONITORPHOTODTL,
                   bRowID = _data.RowID,
                   bActionType = ActionType.EDIT
               },
               true, ActionType.EDIT
               );
        }

        #endregion private functions
    }
}