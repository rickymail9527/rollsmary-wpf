using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Master.MasterService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Master.ViewModel.UsersControls {

    public class UcTelInputViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcTelInputViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCTELINPUT;
        }

        #region Binding

        private DataList<GetTeamTelByRidResult> __inputDataList = new DataList<GetTeamTelByRidResult>();
        public DataList<GetTeamTelByRidResult> InputDataList { get { return __inputDataList; } set { Set(() => InputDataList, ref __inputDataList, value); } }

        private DataList<GetTeamTelByRidResult> __deleteDataList = new DataList<GetTeamTelByRidResult>();
        public DataList<GetTeamTelByRidResult> DeleteDataList { get { return __deleteDataList; } set { Set(() => DeleteDataList, ref __deleteDataList, value); } }



        #endregion Binding

        #region Command

        private RelayCommand<GetTeamTelByRidResult> __delCommand = null;

        public RelayCommand<GetTeamTelByRidResult> DelCommand {
            get {
                if (__delCommand == null) {
                    __delCommand = new RelayCommand<GetTeamTelByRidResult>((param) => this.OnDelCommand(param));
                }
                return __delCommand;
            }
        }

        #endregion Command

        #region Function

        public void AddData(GetTeamTelByRidResult item) {
            InputDataList.Add(new GetTeamTelByRidResult() { RowID = 0, Tel = item.Tel });
            RaisePropertyChanged("InputDataList");
        }

        private void OnDelCommand(GetTeamTelByRidResult item) {
            InputDataList.Remove(item);
            DeleteDataList.Add(item);
            RaisePropertyChanged("InputDataList");
            RaisePropertyChanged("DeleteDataList");
        }

        #endregion Function
    }
}
