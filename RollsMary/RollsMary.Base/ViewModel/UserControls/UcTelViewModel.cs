using GalaSoft.MvvmLight.Command;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System.Collections.Generic;
using System.Collections.ObjectModel;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcTelViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcTelViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCTEL;
            ModuleTitle = "Uc Tel";
        }

        #region Binding        

        private ObservableCollection<dynamic> __TelData;
        public ObservableCollection<dynamic> TelData { get { return __TelData; } set { Set(() => TelData, ref __TelData, value); } }

        private List<object> __SMSData;
        public List<object> SMSData { get { return __SMSData; } set { Set(() => SMSData, ref __SMSData, value); } }

        private List<object> __AppData;
        public List<object> AppData { get { return __AppData; } set { Set(() => AppData, ref __AppData, value); } }


        public List<Share.Models.CountryCodeModel> CountryData { get { return SysInfo.CountryCode; } }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private bool __IsAgent = true;
        public bool IsAgent { get { return __IsAgent; } set { Set(() => IsAgent, ref __IsAgent, value); } }

        #endregion

        #region Command

        private RelayCommand<object> _DelCommand = null;
        public RelayCommand<object> DelCommand {
            get {
                if (_DelCommand == null) {
                    _DelCommand = new RelayCommand<object>((param) => this.OnDelCommand(param));
                }
                return _DelCommand;
            }
        }

        #endregion

        #region Function

        public void AddCommand(object item) {
            TelData.Add(item);
        }

        private void OnDelCommand(object item) {
            TelData.Remove(item);
        }

        #endregion
    }
}