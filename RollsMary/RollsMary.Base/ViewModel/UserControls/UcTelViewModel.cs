using GalaSoft.MvvmLight.Command;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows.Input;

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

        private List<object> __SCSMSData;
        public List<object> SCSMSData { get { return __SCSMSData; } set { Set(() => SCSMSData, ref __SCSMSData, value); } }

        private List<object> __SMSCRMData;
        public List<object> SMSCRMData { get { return __SMSCRMData; } set { Set(() => SMSCRMData, ref __SMSCRMData, value); } }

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

        private ICommand _CheckAllCommand;
        public ICommand CheckAllCommand {
            get {
                if (_CheckAllCommand == null) {
                    _CheckAllCommand = new RelayCommand(() => OnCheckAllCommand());
                }
                return _CheckAllCommand;
            }
        }

        private ICommand _UncheckAllCommand;
        public ICommand UncheckAllCommand {
            get {
                if (_UncheckAllCommand == null) {
                    _UncheckAllCommand = new RelayCommand(() => OnUnCheckAllCommand());
                }
                return _UncheckAllCommand;
            }
        }

        private void OnUnCheckAllCommand() {
            SetCheckAll = false;
        }
        private void OnCheckAllCommand() {
            SetCheckAll = true;
        }

        private bool __SetCheckAll = false;
        public bool SetCheckAll { get { return __SetCheckAll; } set { Set(() => SetCheckAll, ref __SetCheckAll, value); } }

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