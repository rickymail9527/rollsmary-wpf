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
        public ObservableCollection<dynamic> TelData {
            get { return __TelData; }
            set { Set(() => TelData, ref __TelData, value); }
        }

        private List<object> __SMSData;
        public List<object> SMSData { get { return __SMSData; } set { Set(() => SMSData, ref __SMSData, value); } }

        private List<object> __AppData;
        public List<object> AppData { get { return __AppData; } set { Set(() => AppData, ref __AppData, value); } }

        private List<object> __SCSMSData;
        public List<object> SCSMSData { get { return __SCSMSData; } set { Set(() => SCSMSData, ref __SCSMSData, value); } }

        private List<object> __SMSCRMData;
        public List<object> SMSCRMData { get { return __SMSCRMData; } set { Set(() => SMSCRMData, ref __SMSCRMData, value); } }

        private List<object> __SMSEXPData;
        public List<object> SMSEXPData { get { return __SMSEXPData; } set { Set(() => SMSEXPData, ref __SMSEXPData, value); } }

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

        private bool _IsEnabledCRMSMS = false;
        public bool IsEnabledCRMSMS {
            get { return _IsEnabledCRMSMS; }
            set { Set(() => IsEnabledCRMSMS, ref _IsEnabledCRMSMS, value); }
        }

        private ICommand _CheckAllCommand2;
        public ICommand CheckAllCommand2 {
            get {
                if (_CheckAllCommand2 == null) {
                    _CheckAllCommand2 = new RelayCommand(() => OnCheckAllCommand2());
                }
                return _CheckAllCommand2;
            }
        }

        private ICommand _UncheckAllCommand2;
        public ICommand UncheckAllCommand2 {
            get {
                if (_UncheckAllCommand2 == null) {
                    _UncheckAllCommand2 = new RelayCommand(() => OnUnCheckAllCommand2());
                }
                return _UncheckAllCommand2;
            }
        }

        private void OnUnCheckAllCommand2() {
            SetCheckAll2 = false;
        }
        private void OnCheckAllCommand2() {
            SetCheckAll2 = true;
        }

        private bool __SetCheckAll2 = false;
        public bool SetCheckAll2 { get { return __SetCheckAll2; } set { Set(() => SetCheckAll2, ref __SetCheckAll2, value); } }

        private bool _IsEnabledCageUpdate = false;
        public bool IsEnabledCageUpdate {
            get { return _IsEnabledCageUpdate; }
            set {
                Set(() => IsEnabledCageUpdate, ref _IsEnabledCageUpdate, value);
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