using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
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
using System.Windows.Input;

namespace RollsMary.Foreign.ViewModel {
    public class ForeignGameSiteViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ForeignGameSiteViewModel>(TypeKey);
        }

        #region private members
        private IForeignRepository __repository;
        private long __pForeignGameSiteRid;
        private string __gameSiteCode;
        #endregion

        public ForeignGameSiteViewModel(IForeignRepository pRepository) {
            __repository = pRepository;
        }

        #region data binding
        private GetForeignGameSiteResult _ForeignGameSiteResult;
        public GetForeignGameSiteResult ForeignGameSiteResult { get { return _ForeignGameSiteResult; } set { Set(() => ForeignGameSiteResult, ref _ForeignGameSiteResult, value); } }


        private List<GetForeignGameSiteLstResult> _ForeignGameSiteLst;
        public List<GetForeignGameSiteLstResult> ForeignGameSiteLst { get { return _ForeignGameSiteLst; } set { Set(() => ForeignGameSiteLst, ref _ForeignGameSiteLst, value); } }

        private ObservableCollection<Option> _GameSiteLst;
        public ObservableCollection<Option> GameSiteLst { get { return _GameSiteLst; } set { Set(() => GameSiteLst, ref _GameSiteLst, value); } }

        private ObservableCollection<GetForeignGameSiteDtl_ByGameSiteRowIDResult> _ForeignGameSiteDtlLst = new ObservableCollection<GetForeignGameSiteDtl_ByGameSiteRowIDResult>();
        public ObservableCollection<GetForeignGameSiteDtl_ByGameSiteRowIDResult> ForeignGameSiteDtlLst { get { return _ForeignGameSiteDtlLst; } set { Set(() => ForeignGameSiteDtlLst, ref _ForeignGameSiteDtlLst, value); } }

        private bool _isGameSiteEnable = true;
        public bool IsGameSiteEnable { get { return _isGameSiteEnable; } set { Set(() => IsGameSiteEnable, ref _isGameSiteEnable, value); } }

        private bool _isCurrCodeEnable = true;
        public bool IsCurrCodeEnable { get { return _isCurrCodeEnable; } set { Set(() => IsCurrCodeEnable, ref _isCurrCodeEnable, value); } }
        #endregion 

        #region ICommand
        private ICommand _GridEdit;
        public ICommand GridEdit {
            get {
                if (_GridEdit == null) {
                    _GridEdit = new RelayCommand<object>(EditDtlData);
                }
                return _GridEdit;
            }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.FOREIGNGAMESITE;
            SetDtlTitleName(Lang.typeFOREIGNGAMESITE_Core);
            //this.TitleName = Lang.typeFOREIGNGAMESITE_Core;
            ModuleTitle = Lang.typeFOREIGNGAMESITE_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {

            LoadGameSite();
            LoadForeignGameSiteLst();
            switch (ParamIn.bActionType) {
                case ActionType.INSERT:
                    Set_CommandEnable(CommandLst.AddCommand, false);
                    __pForeignGameSiteRid = 0;
                    ForeignGameSiteResult = new GetForeignGameSiteResult() {
                        wStatus = 'O',
                        wGameSiteCode = "",
                        wCustFxRate = 1,
                        wCustFxRateDiv = 1,
                        wCapitalFxRate = 1,
                        wCapitalFxRateDiv = 1,
                        wMinBet = 0,
                        wMaxBet = 0
                    };
                    break;
                case ActionType.EDIT:
                    __pForeignGameSiteRid = ParamIn.bRowID;
                    LoadData(__pForeignGameSiteRid);
                    IsGameSiteEnable = false;
                    IsCurrCodeEnable = false;
                    break;
                default:
                    break;
            }


            LoadForeignGameSiteDtl(__pForeignGameSiteRid);
        }

        public override bool Before_SaveCommand() {
            ForeignGameSiteResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            ForeignGameSiteResult.wCreateDateTime = DateTime.UtcNow.AddHours(8);

            if ((ForeignGameSiteResult.wStatus != 'O' && ForeignGameSiteResult.wStatus != 'C' || (ForeignGameSiteResult.wCustFxRate == 0 || ForeignGameSiteResult.wCustFxRateDiv == 0) || String.IsNullOrEmpty(ForeignGameSiteResult.wCurrCode))) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing);
                return false;
            } else if (__gameSiteCode != ForeignGameSiteResult.wGameSiteCode) {
                var _count = ForeignGameSiteLst.Where(q => q.wGameSiteCode == ForeignGameSiteResult.wGameSiteCode).Count();
                if (_count > 0) {
                    ShowMessage(DialogType.Caution, Lang.txtMsgInfoRecExisted);
                    return false;
                }
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            if (PageActionType == ActionType.INSERT) {
                //ForeignGameSiteResult.wCurrCode = this.cbCurrency.SelectedValue.ToString();
                //ForeignGameSiteResult.wGameSiteCode = this.cbGameSite.SelectedValue.ToString();
                ForeignGameSiteResult.wGameSiteCName = GameSiteLst.Where(q => q.Key == ForeignGameSiteResult.wGameSiteCode).FirstOrDefault().Title;
            } else if (PageActionType == ActionType.EDIT) {
                //ForeignGameSiteResult.wStatus = this.lbStatus.SelectedValue.ToString();
            }
            //_data.wRemark = this.tbRemark.Text;
            //_data.wMinBet = Convert.ToDecimal(numMinBet.Value);
            //_data.wMaxBet = Convert.ToDecimal(numMaxBet.Value);
            ForeignGameSiteResult.wUpdBy = UpdateUserRid ?? LoginInfo.wUserRid;
            ForeignGameSiteResult.wUpdDt = DateTime.UtcNow.AddHours(8);

            if (ForeignGameSiteResult.wStatus == 'C')
                ForeignGameSiteResult.wTerminatedDateTime = DateTime.UtcNow.AddHours(8);
            else if (ForeignGameSiteResult.wStatus == 'O')
                ForeignGameSiteResult.wTerminatedDateTime = null;

            SaveData();
        }

        public override void Run_AddCommand() {
            CreatePopup(typeof(ForeignGameSiteDtlView), ViewModelCode.FOREIGNGAMESITEDTL,
                  new ModelBase() {
                      bRowID = -1,
                      bActionType = ActionType.INSERT,
                      bFunctionCd = ViewModelCode.FOREIGNGAMESITEDTL,
                      bData = ForeignGameSiteResult
                  }, true, ActionType.INSERT);
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            if (pRtnType == PopupResultType.Success) {
                LoadForeignGameSiteDtl(__pForeignGameSiteRid);
            }
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetForeignGameSiteDtl_ByGameSiteRowIDResult>(pListView);
        //}

        #endregion

        #region private functions
        private void EditDtlData(object pData) {
            if (pData != null) {
                GetForeignGameSiteDtl_ByGameSiteRowIDResult _data = pData as GetForeignGameSiteDtl_ByGameSiteRowIDResult;
                CreatePopup(typeof(ForeignGameSiteDtlView), ViewModelCode.FOREIGNGAMESITEDTL,
                    new ModelBase() {
                        bRowID = _data.RowID,
                        bActionType = ActionType.EDIT,
                        bFunctionCd = ViewModelCode.FOREIGNGAMESITEDTL,
                        bData = ForeignGameSiteResult
                    },
                    true, ActionType.EDIT);
            }
        }

        private void LoadGameSite() {
            GameSiteLst = new ObservableCollection<Option>(Share.Global.OptionLst.ForeignGameSiteList.Options.OrderBy(x => x.Title).ToList());
        }
        private async void LoadForeignGameSiteLst() {
            var _rp = await __repository.GetForeignGameSiteLst("", "", 1, int.MaxValue);
            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                ForeignGameSiteLst = _rp.wLst.ToList();
            }
        }
        private async void LoadData(long pRowId) {
            try {
                IsBusy = true;
                GetForeignGameSite_ByRowIDRp _rp = await __repository.GetForeignGameSite_ByRowID(pRowId);
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    ForeignGameSiteResult = _rp.wLst.FirstOrDefault();
                    __gameSiteCode = ForeignGameSiteResult.wGameSiteCode;
                } else {

                }
            } finally {
                IsBusy = false;
            }
        }
        private async void SaveData() {
            try {
                IsBusy = true;
                SetBaseRp _rp = await __repository.SetForeignGameSite(new List<GetForeignGameSiteResult>() { ForeignGameSiteResult }, PageActionType);
                if (_rp.msg == "OK" && _rp.ReturnRowIDList.Any(x => x > 0)) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    //__pForeignGameSiteRid = _data.RowID;
                    //__gameGameCName = _data.wGameSiteCName;

                    ForeignGameSiteResult.RowID = __pForeignGameSiteRid = _rp.ReturnRowIDList.FirstOrDefault();
                    PageActionType = ActionType.EDIT;
                    Set_CommandEnable(CommandLst.AddCommand, true, false);
                    //Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + Environment.NewLine + _rp.msg);
                }
            } finally {
                IsBusy = false;
            }
        }
        private async void LoadForeignGameSiteDtl(long pGameSiteRowId) {
            var _rp = await __repository.GetForeignGameSiteDtl_ByGameSiteRowID(pGameSiteRowId);
            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                ForeignGameSiteDtlLst = new ObservableCollection<GetForeignGameSiteDtl_ByGameSiteRowIDResult>(_rp.wLst);
            } else {
                if (ForeignGameSiteDtlLst != null)
                    ForeignGameSiteDtlLst.Clear();
            }
        }
        #endregion
    }
}
