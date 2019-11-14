using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System.Collections.Generic;

namespace RollsMary.Agent.ViewModel.UserControls {

    public class UcTelInputViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcTelInputViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCTELINPUT;
        }

        #region Binding

        private DataList<GetUsrSMSTel_ByAgentCodeInResult> __inputDataList = new DataList<GetUsrSMSTel_ByAgentCodeInResult>();
        public DataList<GetUsrSMSTel_ByAgentCodeInResult> InputDataList { get { return __inputDataList; } set { Set(() => InputDataList, ref __inputDataList, value); } }

        public List<Share.Models.CountryCodeModel> CountryData { get { return SysInfo.CountryCode; } }

        #endregion Binding

        #region Command

        private RelayCommand<GetUsrSMSTel_ByAgentCodeInResult> __delCommand = null;

        public RelayCommand<GetUsrSMSTel_ByAgentCodeInResult> DelCommand {
            get {
                if (__delCommand == null) {
                    __delCommand = new RelayCommand<GetUsrSMSTel_ByAgentCodeInResult>((param) => this.OnDelCommand(param));
                }
                return __delCommand;
            }
        }

        #endregion Command

        #region Function

        public void AddData(GetUsrSMSTel_ByAgentCodeInResult item) {
            InputDataList.Add(item);
            RaisePropertyChanged("InputDataList");
        }

        private void OnDelCommand(GetUsrSMSTel_ByAgentCodeInResult item) {
            InputDataList.Remove(item);
            RaisePropertyChanged("InputDataList");
        }

        #endregion Function
    }
}