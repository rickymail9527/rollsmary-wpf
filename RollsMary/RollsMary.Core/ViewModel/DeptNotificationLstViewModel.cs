using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Core.CoreService;
using RollsMary.Core.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Core.ViewModel {
    public class DeptNotificationLstViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<DeptNotificationLstViewModel>(TypeKey);
        }

        #region private properties
        private ICoreRepository _repository = new CoreRepository();
        #endregion private properties

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.DEPTNOTIFICATIONLST;
            //ModuleTitle = Lang.typeDeptNotificationLST_Core;
            //TitleName = Lang.typeDeptNotificationLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            HideColumns = "";

            Set_CommandEnable();

            Set_CommandEnable(CommandLst.SaveCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);

            RaisePropertyChanged("txtHeader");

            _UcPagerVM.PageSize = 10;
            _UcPagerVM2.PageSize = 10;
            Run_Base_Command(CommandLst.SearchCommand);
            //LoadNewNotification();
            //LoadSentInCompleteNotification();
            base.Preload();
        }

        #region getters and setters

        private bool __isBusy2;
        public bool IsBusy2 {
            get {
                return __isBusy2;
            }
            set {
                Set(() => IsBusy2, ref __isBusy2, value);
                Variable.TypeKeyIsBusyDict[this.TypeKey] = value;
                TypeKey = TypeKey;
                Variable.OnGlobalPropertyChanged(Variable.Type.TypeKeyIsBusy.ToString());
            }
        }

        private string __HideColumns = "";
        public string HideColumns {
            get { return __HideColumns; }
            set { Set(() => HideColumns, ref __HideColumns, value); }
        }

        public string txtHeader { get { return TitleName; } }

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

        private UcPagerViewModel _UcPagerVM2;
        public UcPagerViewModel UcPagerVM2 {
            get {
                if (_UcPagerVM2 == null) {
                    _UcPagerVM2 = new UcPagerViewModel();
                    _UcPagerVM2.PropertyChanged += _UcPagerVM2_PropertyChanged;
                }
                return _UcPagerVM2;
            }
        }

        private ObservableCollection<GetDeptNoticficationListResult> _DeptNotificationListResult;
        public ObservableCollection<GetDeptNoticficationListResult> DeptNotificationListResult {
            get { return _DeptNotificationListResult; }
            set { Set(() => DeptNotificationListResult, ref _DeptNotificationListResult, value); }
        }

        private ObservableCollection<GetDeptNoticficationListResult> _MarkedNotificationListResult = new ObservableCollection<GetDeptNoticficationListResult>();

        private ObservableCollection<GetDeptNoticficationListResult> _SentNotificationListResult;
        public ObservableCollection<GetDeptNoticficationListResult> SentNotificationListResult {
            get { return _SentNotificationListResult; }
            set { Set(() => SentNotificationListResult, ref _SentNotificationListResult, value); }
        }

        private ICommand __GoToDetailPage;
        public ICommand GoToDetailPage {
            get {
                if (__GoToDetailPage == null) {
                    __GoToDetailPage = new RelayCommand<object>((param) => OnGoToDetailPage(param));
                }
                return __GoToDetailPage;
            }
        }


        private ICommand __OnMarkedCommand;
        public ICommand OnMarkedCommand {
            get {
                if (__OnMarkedCommand == null) {
                    __OnMarkedCommand = new RelayCommand<object>((param) => MarkedCommand(param));
                }
                return __OnMarkedCommand;
            }
        }

        #endregion

        #region function

        private void MarkedCommand(object pRecord) {
            var _r = pRecord as GetDeptNoticficationListResult;
            if (_MarkedNotificationListResult == null) {
                _MarkedNotificationListResult = new ObservableCollection<GetDeptNoticficationListResult>();
            }
            if (_r.MarkDone == true) {
                _MarkedNotificationListResult.Add(_r);
            } else {
                _MarkedNotificationListResult = new ObservableCollection<GetDeptNoticficationListResult>(_MarkedNotificationListResult.Where(m => m.RowID != _r.RowID).ToList());
            }
        }
        public override void Run_AddCommand() {

            base.Run_AddCommand();
        }
        public override void Run_ResetCommand() {
            _UcPagerVM.PageNum = 1;
            _UcPagerVM2.PageNum = 1;
            Run_Base_Command(CommandLst.SearchCommand);
            _MarkedNotificationListResult.Clear();
            base.Run_ResetCommand();
        }
        public override bool Before_SearchCommand() {

            return base.Before_SearchCommand();
        }
        public override void Run_SearchCommand() {
            //LoadData();
            _UcPagerVM.PageNum = 1;
            _UcPagerVM2.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override bool Before_SaveCommand() {
            if (_MarkedNotificationListResult.Count() <= 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgInvalidInputData);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadNewNotification();
                    break;
            }
        }

        void _UcPagerVM2_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadSentInCompleteNotification();
                    break;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {

            if (pRtnType == PopupResultType.Success) {
                DeptNotificationListResult = new ObservableCollection<GetDeptNoticficationListResult>();
                Run_Base_Command(CommandLst.SearchCommand);
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private async void LoadNewNotification() {
            IsBusy = true;
            try {
                DeptNotificationListResult = new ObservableCollection<GetDeptNoticficationListResult>();
                GetDeptNoticficationListRt _rt = new GetDeptNoticficationListRt();
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                _rt.pToCompNo = LoginInfo.wCompNo;
                _rt.pToDeptRid = (LoginInfo.wDeptRid ?? 0);
                _rt.pStatus = 'O';
                GetDeptNoticficationListRp _u = await _repository.GetDeptNoticficationListAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        var _tmp = _u.wLst.ToList();

                        foreach (var _r in _tmp) {
                            if (_MarkedNotificationListResult.Select(d => d.RowID).Contains(_r.RowID)) {
                                _r.MarkDone = true;
                            }
                        }

                        DeptNotificationListResult = new ObservableCollection<GetDeptNoticficationListResult>(_tmp);
                        _UcPagerVM.RecordCount = DeptNotificationListResult.Select(s => s.wCnt).FirstOrDefault() ?? 0;

                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (DeptNotificationListResult != null) {
                            DeptNotificationListResult.Clear();
                        }

                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadSentInCompleteNotification() {
            IsBusy2 = true;
            try {
                SentNotificationListResult = new ObservableCollection<GetDeptNoticficationListResult>();
                GetDeptNoticficationListRt _rt = new GetDeptNoticficationListRt();
                _rt.bPageNum = _UcPagerVM2.PageNum;
                _rt.bPageSize = _UcPagerVM2.PageSize;
                _rt.pCompNo = LoginInfo.wCompNo;
                _rt.pFmDeptRid = (LoginInfo.wDeptRid ?? 0);
                _rt.pStatus = 'O';
                GetDeptNoticficationListRp _u = await _repository.GetDeptNoticficationListAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SentNotificationListResult = new ObservableCollection<GetDeptNoticficationListResult>(_u.wLst);
                        _UcPagerVM2.RecordCount = SentNotificationListResult.Select(s => s.wCnt).FirstOrDefault() ?? 0;

                    } else {
                        _UcPagerVM2.RecordCount = 0;
                        if (SentNotificationListResult != null) {
                            SentNotificationListResult.Clear();
                        }

                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy2 = false;
            }
        }

        private async void SaveData() {
            List<SetDeptNotificationResult> _Lst = new List<SetDeptNotificationResult>();
            List<GetDeptNoticficationListResult> _tmp = _MarkedNotificationListResult.ToList();

            foreach (var _r in _tmp) {
                _Lst.Add(new SetDeptNotificationResult() {
                    RowID = _r.RowID,
                    wUpdBy = base.UpdateUserRid ?? LoginInfo.wUserRid,
                    wStatus = 'C'
                });
            }

            SetDeptNotificationRt _rt = new SetDeptNotificationRt() { pData = _Lst.ToArray(), bActionType = 'U' };
            SetDeptNotificationRp _u = await _repository.SetDeptNotificationAsync(_rt);

            if (_u.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                LoadNewNotification();
                LoadSentInCompleteNotification();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        private async void OnGoToDetailPage(object pRecord) {
            GetDeptNoticficationListResult _r = pRecord as GetDeptNoticficationListResult;
            if (LoginInfo.RoleFunctionList.Where(m => m.wFunctionCd == _r.wFunctionCd).Any()) {
                List<SetDeptNotificationResult> _Lst = new List<SetDeptNotificationResult>();
                List<GetDeptNoticficationListResult> _tmp = _MarkedNotificationListResult.ToList();

                _Lst.Add(new SetDeptNotificationResult() {
                    RowID = _r.RowID,
                    wUpdBy = base.UpdateUserRid ?? LoginInfo.wUserRid,
                    wStatus = 'C'
                });

                SetDeptNotificationRt _rt = new SetDeptNotificationRt() { pData = _Lst.ToArray(), bActionType = 'U' };
                SetDeptNotificationRp _u = await _repository.SetDeptNotificationAsync(_rt);

                RoleFunctionModel _rf = LoginInfo.RoleFunctionList.Where(m => m.wFunctionCd == _r.wFunctionCd).FirstOrDefault();
                base.Run_CloseCommand();
                CreatePage(_rf.wDllName, _rf.wNamespace, _rf.wFunctionCd, new ModelBase() { bFunctionCd = _rf.wFunctionCd, bRefNo = _r.wRefNo }, ActionType.NAVIGATE);
            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgUNAUTHORIZED);
            }

        }
        #endregion
    }
}
