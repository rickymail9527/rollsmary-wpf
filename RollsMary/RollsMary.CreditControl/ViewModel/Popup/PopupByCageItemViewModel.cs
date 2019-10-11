using RollsMary.Base.ViewModel;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Windows;

namespace RollsMary.CreditControl.ViewModel.Popup {
    public class PopupByCageItemViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupByCageItemViewModel>(TypeKey);
        }

        #region properties

        private CreditControlRepository __repository;
        private string __listViewName = string.Empty;

        #endregion

        #region constructor

        public PopupByCageItemViewModel() {
            __repository = new CreditControlRepository();
        }
        #endregion constructor

        #region getter and setter
        private Visibility _visAgentCredit = Visibility.Collapsed;
        public Visibility VisAgentCredit { get { return _visAgentCredit; } set { Set(() => VisAgentCredit, ref _visAgentCredit, value); } }

        private ObservableCollection<GetAgentCredit_AgentCodeInResult> _AgentCreditLst;
        public ObservableCollection<GetAgentCredit_AgentCodeInResult> AgentCreditLst { get { return _AgentCreditLst; } set { Set(() => AgentCreditLst, ref _AgentCreditLst, value); } }

        private Int32 _wRecordCount = 0;
        public Int32 wRecordCount { get { return _wRecordCount; } set { Set(() => wRecordCount, ref _wRecordCount, value); } }

        #endregion getter and setter

        #region public functions

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.EXPENDCARDINOROUTSIDE;
            ModuleTitle = Lang.typeEXPENDCARDINOROUTSIDE_Core;
            this.TitleName = Lang.typeEXPENDCARDINOROUTSIDE_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.ExportCommand, false);
            if (ParamIn != null) {
                if (ParamIn.bMsg == "AgentCredit") {
                    LoadAgentCredit();
                }
            }
            base.Preload();
        }

        public override void Run_ListViewExportCommand(object pListView) {
            base.Base_ListViewExport<GetAgentCredit_AgentCodeInResult>(pListView);
        }

        #endregion public functions

        #region private functions

        private async void LoadAgentCredit() {
            IsBusy = true;
            try {
                __listViewName = "AgentCredit";
                VisAgentCredit = Visibility.Visible;
                GetAgentCredit_AgentCodeInRt _rt = new GetAgentCredit_AgentCodeInRt() { pAgentCodeIn = ParamIn.bAgentCodeIn, bUserLineGrp = LoginInfo.wLineGrp };
                GetAgentCredit_AgentCodeInRp _u = await __repository.GetAgentCredit_AgentCodeIn(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        AgentCreditLst = new ObservableCollection<GetAgentCredit_AgentCodeInResult>(_u.wLst);
                        wRecordCount = AgentCreditLst.Count;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }

        }
        #endregion

    }
}
