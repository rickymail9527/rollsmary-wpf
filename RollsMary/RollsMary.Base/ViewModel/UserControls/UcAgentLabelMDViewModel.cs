using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using System.Collections.ObjectModel;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcAgentLabelMDViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAgentLabelMDViewModel>(TypeKey);
        }

        private BaseRepository __repository = new BaseRepository();
        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTLABELMD";
            ModuleTitle = "Uc Agent Label MD";
        }

        public UcAgentLabelMDViewModel() {
        }

        private string __wFunctionCd = "";
        public string wFunctionCd { get { return __wFunctionCd; } set { Set(() => wFunctionCd, ref __wFunctionCd, value); } }

        private string __wLang = "zh-TW";
        public string wLang { get { return __wLang; } set { Set(() => wLang, ref __wLang, value); GetAgentLabelMD(); } }

        private string __wAgentCodeIn = "";
        public string wAgentCodeIn { get { return __wAgentCodeIn; } set { Set(() => wAgentCodeIn, ref __wAgentCodeIn, value); GetAgentLabelMD(); } }

        private ObservableCollection<GetAgentLabel_MDResult> __AgentLabelList;
        public ObservableCollection<GetAgentLabel_MDResult> AgentLabelList { get { return __AgentLabelList; } set { Set(() => AgentLabelList, ref __AgentLabelList, value); } }

        private Visibility __VisLabel;
        public Visibility VisLabel { get { return __VisLabel; } set { Set(() => VisLabel, ref __VisLabel, value); } }

        private async void GetAgentLabelMD() {
            if (!string.IsNullOrEmpty(wAgentCodeIn) && !string.IsNullOrEmpty(wFunctionCd) && !string.IsNullOrEmpty(wLang)) {

                GetAgentLabelMDRp _u = await __repository.GetAgentLabelMDAsync(new GetAgentLabelMDRt() { pAgentCodeIn = wAgentCodeIn, pFunctionCd = wFunctionCd, pLang = wLang });
                AgentLabelList = null;

                if (_u.wRecordCount > 0) {
                    AgentLabelList = new ObservableCollection<GetAgentLabel_MDResult>(_u.wLst);
                    VisLabel = Visibility.Visible;

                } else {
                    AgentLabelList = null;
                    VisLabel = Visibility.Collapsed;

                }
            }
        }

    }
}