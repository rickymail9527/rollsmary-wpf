using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System.Collections.Generic;
using System.Collections.ObjectModel;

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
        private ObservableCollection<dynamic> __inputDataList;
        public ObservableCollection<dynamic> InputDataList {
            get { return __inputDataList; ; }
            set { Set(() => InputDataList, ref __inputDataList, value); }
        }

        public List<Share.Models.CountryCodeModel> CountryData { get { return SysInfo.CountryCode; } }

        private bool _isShowTel = false;
        public bool IsShowTel {
            get { return _isShowTel; }
            set {
                Set(() => IsShowTel, ref _isShowTel, value);
            }
        }

        #endregion Binding

        #region Command

        private RelayCommand<UcTelInputModel> __delCommand = null;

        public RelayCommand<UcTelInputModel> DelCommand {
            get {
                if (__delCommand == null) {
                    __delCommand = new RelayCommand<UcTelInputModel>((param) => this.OnDelCommand(param));
                }
                return __delCommand;
            }
        }

        #endregion Command

        #region Function

        public void AddData(UcTelInputModel item) {
            if (InputDataList == null) {
                InputDataList = new ObservableCollection<dynamic>();
            }
            InputDataList.Add(item);
            RaisePropertyChanged("InputDataList");
        }

        private void OnDelCommand(UcTelInputModel item) {
            InputDataList.Remove(item);
            RaisePropertyChanged("InputDataList");
        }

        #endregion Function
    }
}
