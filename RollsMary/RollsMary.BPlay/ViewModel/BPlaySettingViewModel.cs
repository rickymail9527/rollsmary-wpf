using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.BPlay.BPlayService;
using RollsMary.BPlay.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.BPlay.ViewModel {
    public class BPlaySettingViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BPlaySettingViewModel>(TypeKey);
        }

        private IBPlayRepository __repository;

        public BPlaySettingViewModel(IBPlayRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {

            FunctionCd = ViewModelCode.BPLAY_SETTING;
            ModuleTitle = Lang.typeBPLAY_SETTING_Core;
            TitleName = Lang.typeBPLAY_SETTING_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetBPlaySetResult>(pListView);
        //}

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowCurrCode = false,
                        pCompIsShowLocation = false,
                        pCompIsShowAllCompany = false,
                        pCompIsShowBPlayCompany = true
                    });
                    _spvm.UcCompanyVM.IsBPlayCompany = true;
                    _spvm.UcCompanyVM.IsShowComp = true;
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false, pDate_YearMthText = Lang.txtYearMth });
                }
                return _spvm;
            }
        }

        #endregion

        #region Command

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {

            Load_Data();

            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);

            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {

            Insert_Data();

            base.Run_AddCommand();
        }

        public override bool Before_SaveCommand() {

            if (BPlaySetData.GetChange().Count == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                return false;
            }
            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {

            Save_Data();

            base.Run_SaveCommand();
        }

        private ICommand __DelCommand;

        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetBPlaySetResult)param));
                }
                return __DelCommand;
            }
        }

        #endregion

        #region Data Binding

        private DataList<GetBPlaySetResult> __BPlaySetData = null;

        public DataList<GetBPlaySetResult> BPlaySetData { get { return __BPlaySetData; } set { Set(() => BPlaySetData, ref __BPlaySetData, value); } }

        private string __HideColumns = "30";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        #endregion

        #region Function

        private async void Load_Data() {
            try {
                IsBusy = true;
                bool _IsAllSelectRollModeComp = SysInfo.IsAllSelectRollModeComp(SearchPanelVM.UcCompanyVM.wCompNo);

                HideColumns = _IsAllSelectRollModeComp ? "" : "4,6,7";

                GetBPlaySetRp _u = await __repository.GetBPlaySetAsync(new GetBPlaySetRt() { pCompNo = SearchPanelVM.UcCompanyVM.wCompNo, pYearMth = SearchPanelVM.UcDateVM.wYearMth });

                if (_u.wRecordCount > 0) {
                    BPlaySetData = new DataList<GetBPlaySetResult>(_u.wLst.OrderBy(o => o.wCustType)
                        .ThenBy(o => o.wPlayType)
                        .ThenBy(o => o.wCapitalType)
                        .ThenBy(o => o.wCurrCode)
                        .ThenBy(o => o.wChipCode)
                        .ThenBy(o => o.wAgentRatio)
                        );
                    if (SearchPanelVM != null)
                        SearchPanelVM.ShowShortSearchPanel();
                } else {
                    BPlaySetData = new DataList<GetBPlaySetResult>();
                }

                Set_CommandEnable(CommandLst.AddCommand, true, false);
                Set_CommandEnable(CommandLst.SaveCommand, true, false);
            } finally {
                IsBusy = false;
            }
        }

        private void Insert_Data() {

            BPlaySetData.Insert(0, new GetBPlaySetResult() {
                wCompNo = _spvm.UcCompanyVM.wCompNo,
                wYearMth = _spvm.UcDateVM.wYearMth,
                wPlayType = "ALL",
                wCapitalType = "C",
                wCustType = 'N',
                wForeignType = 'N',
                wForeignCommRate = 0,
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wEffectDate = DateTime.UtcNow.AddHours(8),
                wIsDiffRate = 'N'
            });

        }

        private void Del_Data(GetBPlaySetResult pItem) {
            BPlaySetData.Remove(pItem);
        }

        private void Save_Data() {
            try {
                IsBusy = true;
                DataList<GetBPlaySetResult> UpdateData = BPlaySetData.GetChange();
                foreach (var item in UpdateData) {
                    item.wUpdBy = UpdateUserRid ?? 0;
                }
                SetBPlaySetRp _u = __repository.SetBPlaySet(new SetBPlaySetRt() { bMainCompNo = LoginInfo.wCompMainNo, pLst = UpdateData.ToArray() });

                if (_u.ErrCode == 0) {
                    Load_Data();
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);

            } finally {
                IsBusy = false;
            }
        }

        #endregion



    }



}