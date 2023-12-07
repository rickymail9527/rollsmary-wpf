using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Foreign.ForeignService;
using RollsMary.Foreign.Service;
using RollsMary.Foreign.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Foreign.ViewModel {
    public class ForeignTourViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ForeignTourViewModel>(TypeKey);
        }

        #region properties

        private IForeignRepository __repository;
        private ActionType __PageType;
        private long __rowId = 0;
        private bool __resetFlag = false;

        #endregion

        public ForeignTourViewModel() {
            __repository = new ForeignRepository();
        }

        #region getter and setter

        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.wAgentCodeText = Lang.global_txtAgent;
                }
                return _UcAgentVM;
            }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 10;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private bool _IsDtlBusy;
        public bool IsDtlBusy { get { return _IsDtlBusy; } set { Set(() => IsDtlBusy, ref _IsDtlBusy, value); } }

        private Visibility _VisForeignTourNo = Visibility.Collapsed;
        public Visibility VisForeignTourNo { get { return _VisForeignTourNo; } set { Set(() => VisForeignTourNo, ref _VisForeignTourNo, value); } }

        private Visibility _VisTerminatedDateTime = Visibility.Collapsed;
        public Visibility VisTerminatedDateTime { get { return _VisTerminatedDateTime; } set { Set(() => VisTerminatedDateTime, ref _VisTerminatedDateTime, value); } }

        private bool _IsForeignTourNoEnable;
        public bool IsForeignTourNoEnable { get { return _IsForeignTourNoEnable; } set { Set(() => IsForeignTourNoEnable, ref _IsForeignTourNoEnable, value); } }

        private GetForeignTourByRowIdResult _ForeignTourResult;
        public GetForeignTourByRowIdResult ForeignTourResult { get { return _ForeignTourResult; } set { Set(() => ForeignTourResult, ref _ForeignTourResult, value); } }

        private ObservableCollection<GetForeignGameSiteListResult> _GameSiteLst;
        public ObservableCollection<GetForeignGameSiteListResult> GameSiteLst { get { return _GameSiteLst; } set { Set(() => GameSiteLst, ref _GameSiteLst, value); } }

        private ObservableCollection<GetForeignTourDtlByTourRIDResult> _ForeignTourDtl;
        public ObservableCollection<GetForeignTourDtlByTourRIDResult> ForeignTourDtl { get { return _ForeignTourDtl; } set { Set(() => ForeignTourDtl, ref _ForeignTourDtl, value); } }

        #endregion

        #region ICommand

        private ICommand _TourTypeChanged;
        public ICommand TourTypeChanged {
            get {
                if (_TourTypeChanged == null) {
                    _TourTypeChanged = new RelayCommand<string>(ResetGameSite);
                }
                return _TourTypeChanged;
            }
        }

        private ICommand _GridEdit;
        public ICommand GridEdit {
            get {
                if (_GridEdit == null) {
                    _GridEdit = new RelayCommand<object>(EditData);
                }
                return _GridEdit;
            }
        }

        #endregion

        #region public functions

        public override void Preload() {
            if (ParamIn != null) {
                __rowId = ParamIn.bRowID;
                __PageType = ParamIn.bActionType;
            }
            Set_CommandEnable(CommandLst.AddCommand, __PageType == ActionType.EDIT);
            LoadGameSite();
            LoadData();
            LoadTourDtl();
            base.Preload();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.FOREIGNTOUR;
            base.TitleName = Lang.txtForeignTourRecord;
            ModuleTitle = Lang.txtForeignTourRecord;
            base.Set_ViewModel();
        }

        public override bool Before_SaveCommand() {
            ForeignTourResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            if (ForeignTourResult.wStartDate == null || UcAgentVM.wAgentCodeIn == null || ForeignTourResult.wGameSite == "" || ForeignTourResult.wTourType == null) {
                ShowMessage(DialogType.Information, Lang.txtMsgInfoInputMissing);
                return false;
            } else
                return true;
        }

        public override void Run_SaveCommand() {
            SaveData();
        }

        public override void Run_AddCommand() {
            CreatePopup(typeof(ForeignTourDtlView),
                ViewModelCode.FOREIGNTOURDTL,
                new ModelBase() {
                    bFunctionCd = ViewModelCode.FOREIGNTOURDTL,
                    bRowID = -1,
                    bData = __rowId,
                    bActionType = ActionType.INSERT,
                },
                true,
                ActionType.INSERT
                );
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadTourDtl();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetForeignTourDtlByTourRIDResult>(pListView);
        //}


        public override async void Run_ListViewExportAllCommand(object pListView) {
            if (pListView is ListView) {
                if (__rowId > 0) {
                    List<GetForeignTourDtlByTourRIDResult> _temp = new List<GetForeignTourDtlByTourRIDResult>();
                    GetByRowIdRt _rt = new GetByRowIdRt() { RowID = __rowId, bPageNum = UcPagerVM.PageNum, bPageSize = UcPagerVM.PageSize };
                    GetForeignTourDtlByTourRIDRp _rp = await __repository.GetForeignTourDtlByTourRID(_rt);
                    if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                        _temp = _rp.wLst.ToList();
                        Share.Helper.Report.ExportToExcel.ExportFromListView<GetForeignTourDtlByTourRIDResult>(pListView as ListView, _temp);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            }
        }

        #endregion

        #region private functions

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    //版面為 [海外開團管理 > 外來團], 用加上SearchStr_Org,
                    LoadTourDtl();
                    break;
            }
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                if (__PageType == ActionType.EDIT) {
                    GetByRowIdRt _rt = new GetByRowIdRt() { RowID = __rowId };
                    GetForeignTourByRowIdRp _rp = await __repository.GetForeignTourByRowId(_rt);
                    if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                        ForeignTourResult = _rp.wLst.FirstOrDefault();
                    }
                    VisForeignTourNo = Visibility.Visible;
                    IsForeignTourNoEnable = false;
                    UcAgentVM.wAgentCodeIn = ForeignTourResult.wAgentCodeIn;
                    if (ForeignTourResult.wStatus == 'C')
                        VisTerminatedDateTime = Visibility.Visible;
                    else
                        VisTerminatedDateTime = Visibility.Collapsed;
                } else {
                    ForeignTourResult = new GetForeignTourByRowIdResult() {
                        RowID = 0,
                        wDate = DateTime.UtcNow.AddHours(8),
                        wStartDate = DateTime.UtcNow.AddHours(8),
                        wForeignTourNo = "-",
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wGameSite = "",
                        wAgentCodeIn = "",
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wStatus = 'O',
                        wForeignTranExist = "N"
                    };
                    //對於新增,第一次也觸發重置事件
                    __resetFlag = true;
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadGameSite() {
            GetForeignGameSiteListRp _rp = await __repository.GetForeignGameSiteList();
            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                GameSiteLst = new ObservableCollection<GetForeignGameSiteListResult>(_rp.wLst);
            } else {
                if (GameSiteLst != null)
                    GameSiteLst.Clear();
            }
        }

        private async void LoadTourDtl() {
            try {
                IsDtlBusy = true;
                if (__rowId > 0) {
                    GetByRowIdRt _rt = new GetByRowIdRt() { RowID = __rowId, bPageNum = UcPagerVM.PageNum, bPageSize = UcPagerVM.PageSize };
                    GetForeignTourDtlByTourRIDRp _rp = await __repository.GetForeignTourDtlByTourRID(_rt);
                    if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                        ForeignTourDtl = new ObservableCollection<GetForeignTourDtlByTourRIDResult>(_rp.wLst);
                        _UcPagerVM.RecordCount = ForeignTourDtl.FirstOrDefault().wCnt ?? 0;
                    } else {
                        if (ForeignTourDtl != null) {
                            ForeignTourDtl.Clear();
                        }
                        _UcPagerVM.RecordCount = 0;
                    }
                }
                UcAgentVM.wIsEnabled = _UcPagerVM.RecordCount == 0;
            } finally {
                IsDtlBusy = false;
            }
        }

        private void ResetGameSite(string pTourType) {
            if (__resetFlag) {
                if (ForeignTourResult.wTourType.ToString() == "LOCAL") {
                    //ForeignTourResult.wGameSite = LoginInfo.wCompNo.ToString();
                    if (GameSiteLst != null) {
                        GetForeignGameSiteListResult option = GameSiteLst.Where(r => r.wGameSiteCode == LoginInfo.wCompNo.ToString()).FirstOrDefault();
                        ForeignTourResult.wGameSite = option == null ? "" : option.wGameSiteCode;
                    }
                }
            } else
                //當綁定記錄的時候不觸發此事件
                __resetFlag = !__resetFlag;
        }

        private void EditData(object pData) {
            if (pData != null) {
                GetForeignTourDtlByTourRIDResult _data = pData as GetForeignTourDtlByTourRIDResult;
                CreatePopup(typeof(ForeignTourDtlView),
                   "",
                   new ModelBase() {
                       bFunctionCd = ViewModelCode.FOREIGNTOURDTL,
                       bRowID = _data.RowID,
                       bData = __rowId,
                       bActionType = ActionType.EDIT
                   },
                   true,
                   ActionType.EDIT
                   );
            }
        }

        private async void SaveData() {
            try {
                IsBusy = true;
                ForeignTourResult.wUpdBy = base.UpdateUserRid ?? 0;
                ForeignTourResult.wUpdDt = DateTime.UtcNow.AddHours(8);
                ForeignTourResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;

                if (ForeignTourResult.wStatus == 'C')
                    ForeignTourResult.wTerminatedDateTime = DateTime.UtcNow.AddHours(8);
                else if (ForeignTourResult.wStatus == 'O')
                    ForeignTourResult.wTerminatedDateTime = null;
                List<GetForeignTourByRowIdResult> _temp = new List<GetForeignTourByRowIdResult>();
                _temp.Add(ForeignTourResult);
                SetForeignTourRt _rt = new SetForeignTourRt() {
                    pData = _temp.ToArray(),
                    bActionType = __PageType == ActionType.EDIT ? 'U' : 'I',
                    bMainCompNo = 10
                };
                GetForeignTourByRowIdRp _rp = await __repository.SetForeignTour(_rt);
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    ForeignTourResult = _rp.wLst.FirstOrDefault();
                    //reset __rowid,__pageType
                    __rowId = ForeignTourResult.RowID;
                    __PageType = ActionType.EDIT;
                    VisForeignTourNo = Visibility.Visible;
                    IsForeignTourNoEnable = false;
                    Set_CommandEnable(CommandLst.AddCommand, true);
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        #endregion

    }
}
