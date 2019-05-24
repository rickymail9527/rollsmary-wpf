using GalaSoft.MvvmLight.Command;
using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Accounting.ViewModel {
    public class CompExpShareLstViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CompExpShareLstViewModel>(TypeKey);
        }

        #region private properties

        private IAccountingRepository __repository = new AccountingRepository();

        #endregion

        #region constructor

        public CompExpShareLstViewModel() {

        }

        #endregion

        #region public function

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.COMPEXPSHARELST;
            TitleName = Lang.typeCOMPEXPSHARELST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override void Run_AddCommand() {
            CreatePopup(typeof(View.CompExpShareDtlView),
                     "",
                     new ModelBase { bActionType = ActionType.INSERT },
                     true,
                     ActionType.INSERT);
            base.Run_AddCommand();
        }

        public override void Run_DelCommand() {
            DeleteData();
            base.Run_DelCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            ActionType _actionType = (ActionType)Enum.Parse(typeof(ActionType), pActionType);
            switch (_actionType) {
                case ActionType.EDIT:
                    CreatePopup(typeof(View.CompExpShareDtlView),
                        "",
                        pParam,
                        true,
                        ActionType.EDIT);
                    break;
                default:
                    break;
            }
            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadData();
        }

        #endregion

        #region getter and setter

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

        private ObservableCollection<GetCompExpShareListResult> _compLst;
        public ObservableCollection<GetCompExpShareListResult> CompanyLst {
            get {
                return _compLst;
            }
            set {
                Set(() => CompanyLst, ref _compLst, value);
            }
        }

        private GetCompExpShareListResult _CompanyResult;
        public GetCompExpShareListResult CompanyResult {
            get {
                return _CompanyResult;
            }
            set {
                Set(() => CompanyResult, ref _CompanyResult, value);
            }
        }

        #endregion

        #region icommand

        private ICommand _editCommand;
        public ICommand EditCommand {
            get {
                if (_editCommand == null) {
                    _editCommand = new RelayCommand<GetCompExpShareListResult>(OnEditData);
                }
                return _editCommand;
            }
        }

        #endregion

        #region private function 

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    //沒有搜尋條件Filter, 所以不用加SearchStr_Org Check
                    LoadData();
                    break;
            }
        }

        private async void LoadData() {
            IsBusy = true;
            try {
                GetCompExpShareListRt _rt = new GetCompExpShareListRt {
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize,
                    bSort = _UcPagerVM.SortParam
                };
                GetCompExpShareListRp _u = await __repository.GetCompExpShareList(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        CompanyLst = new ObservableCollection<GetCompExpShareListResult>(_u.wLst);
                        UcPagerVM.RecordCount = _u.wLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                        CompanyResult = CompanyLst.FirstOrDefault();
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        if (CompanyLst != null) {
                            CompanyLst.Clear();
                        }
                        _UcPagerVM.RecordCount = 0;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    if (CompanyLst != null) {
                        CompanyLst.Clear();
                    }
                    _UcPagerVM.RecordCount = 0;
                }
            } finally {
                IsBusy = false;
            }
        }

        private void OnEditData(GetCompExpShareListResult pData) {
            if (pData == null)
                return;
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase { bData = pData, bActionType = ActionType.EDIT, bRowID = pData.RowID });
        }

        private async void DeleteData() {
            if (CompanyResult == null) {
                return;
            }
            IsBusy = true;
            try {
                List<GetCompExpShare_ByRowIDResult> _compList = new List<GetCompExpShare_ByRowIDResult> { new GetCompExpShare_ByRowIDResult() { RowID = CompanyResult.RowID } };
                OnlyMsgRp _u = await __repository.SetCompExpShare(_compList, 'D');
                if (_u.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                    LoadData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgDelFail + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        #endregion
    }
}
