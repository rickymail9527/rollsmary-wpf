using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class GroupMarkerSetLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<GroupMarkerSetLstViewModel>(TypeKey);
        }

        private IAgentRepository __repository;

        public GroupMarkerSetLstViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {

            FunctionCd = ViewModelCode.GROUPMARKERSET;
            ModuleTitle = Lang.typeGROUPMARKERSET_Core;
            TitleName = Lang.typeGROUPMARKERSET_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowCurrCode = true,
                        pCompIsShowLocation = false,
                        pCompIsShowAllCompany = true,

                    });

                    _spvm.UcCompanyVM.IsShowCage = true;
                    _spvm.UcCompanyVM.IsShowAllCurrency = true;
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

            if (GroupMarkerSetData.GetChange().Count == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                return false;
            }

            if (GroupMarkerSetData.GetChange().Any(x => x.wCompNo != 0 && string.IsNullOrEmpty(x.wCurrCode))) {
                ShowMessage(DialogType.Caution, Lang.global_msgInputCurrCode);
                return false;
            }

            if (GroupMarkerSetData.GetChange().Any(x => x.wProfitRate < 0 || x.wProfitRate > 100)) {
                ShowMessage(DialogType.Caution, Lang.global_MsgRange0To100);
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
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetGroupMarkerSetResult)param));
                }
                return __DelCommand;
            }
        }

        #endregion

        #region Function

        private async void Load_Data() {
            try {
                IsBusy = true;

                GetGroupMarkerSetRp _u = await __repository.GetGroupMarkerSetAsync(new GetGroupMarkerSetRt() { pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn, pCompNo = SearchPanelVM.UcCompanyVM.wCompNo, pCurrCode = SearchPanelVM.UcCompanyVM.wCurrCode, pCageCodeIn = SearchPanelVM.UcCompanyVM.wCageCodeIn });

                if (_u.wRecordCount > 0) {
                    GroupMarkerSetData = new DataList<GetGroupMarkerSetResult>(_u.wLst.OrderBy(o => o.wCompNo)
                        .ThenBy(o => o.wCurrCode)
                        .ThenBy(o => o.wProfitRate)
                        );
                    if (SearchPanelVM != null)
                        SearchPanelVM.ShowShortSearchPanel();
                } else {
                    GroupMarkerSetData = new DataList<GetGroupMarkerSetResult>();
                }

                Set_CommandEnable(CommandLst.AddCommand, true, false);
                Set_CommandEnable(CommandLst.SaveCommand, true, false);
            } finally {
                IsBusy = false;
            }
        }

        private void Insert_Data() {

            GroupMarkerSetData.Add(new GetGroupMarkerSetResult() {
                wCompNo = _spvm.UcCompanyVM.wCompNo,
                wCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn,
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wCurrCode = _spvm.UcCompanyVM.wCompNo == 0 ? "" : _spvm.UcCompanyVM.wCurrCode,
                wStatus = 'A'
            });

        }

        private void Del_Data(GetGroupMarkerSetResult pItem) {
            GroupMarkerSetData.Remove(pItem);
        }

        private void Save_Data() {
            try {
                IsBusy = true;
                DataList<GetGroupMarkerSetResult> UpdateData = GroupMarkerSetData.GetChange();
                foreach (var item in UpdateData) {
                    item.wCompNo = Share.Global.OptionLst.CageLst.OptionsAll.Where(q => q.wCageCodeIn == item.wCageCodeIn).Select(s => s.wCompNo).FirstOrDefault();
                    item.wUpdby = UpdateUserRid ?? 0;
                    item.LineGrp = LoginInfo.wLineGrp;
                    item.wUpdDt = DateTime.UtcNow.AddHours(8);
                }

                SetGroupMarkerSetRp _u = __repository.SetGroupMarkerSet(new SetGroupMarkerSetRt() { bMainCompNo = LoginInfo.wCompMainNo, pData = UpdateData.ToArray() });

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

        #region Data Binding

        private DataList<GetGroupMarkerSetResult> __GroupMarkerSetData = null;

        public DataList<GetGroupMarkerSetResult> GroupMarkerSetData { get { return __GroupMarkerSetData; } set { Set(() => GroupMarkerSetData, ref __GroupMarkerSetData, value); } }

        #endregion



    }
}
