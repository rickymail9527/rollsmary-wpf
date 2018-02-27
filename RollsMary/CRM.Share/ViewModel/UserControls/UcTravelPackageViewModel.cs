using CRM.Share.Provider;
using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Share.ViewModel.UserControls {

    public class UcTravelPackageViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcTravelPackageViewModel>(TypeKey);
            /**************************************************************/
        }

        private IShareRepository __repository;

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCTRAVELPACKAGE;
            ModuleTitle = "Uc Travel Package";
            IsEnable = true;
        }

        #region "getters and setters"

        private bool __isTravelPackageVisible;
        public bool IsTravelPackageVisible {
            get { return __isTravelPackageVisible; }
            set { Set(() => IsTravelPackageVisible, ref __isTravelPackageVisible, value); }
        }

        private long __wEventCodeRid;
        public long wEventCodeRid {
            get { return __wEventCodeRid; }
            set { Set(() => wEventCodeRid, ref __wEventCodeRid, value); }
        }

        private List<Option> __eventCodeLst;
        public List<Option> EventCodeLst {
            get { return __eventCodeLst; }
            set { Set(() => EventCodeLst, ref __eventCodeLst, value); }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
        }

        private bool __isUseTravelPackage;
        public bool IsUseTravelPackage {
            get { return __isUseTravelPackage; }
            set { Set(() => IsUseTravelPackage, ref __isUseTravelPackage, value); }
        }

        private string __wTravePkgRid;
        public string wTravePkgRid {
            get { return __wTravePkgRid; }
            set {
                Set(() => wTravePkgRid, ref __wTravePkgRid, value);
                if ((!string.IsNullOrWhiteSpace(value) ? Convert.ToInt64(value) : 0) > 0)
                    IsUseTravelPackage = true;
            }
        }

        private List<Option> __travelPackageLst;
        public List<Option> TravelPackageLst {
            get { return __travelPackageLst; }
            set { Set(() => TravelPackageLst, ref __travelPackageLst, value); }
        }

        private string __eventCodeText;
        public string EventCodeText {
            get { return __eventCodeText; }
            set { Set(() => EventCodeText, ref __eventCodeText, value); }
        }

        private Option __selectedEventCode;
        public Option SelectedEventCode {
            get { return __selectedEventCode; }
            set {
                Set(() => SelectedEventCode, ref __selectedEventCode, value);
                wEventCodeRid = value != null ? Convert.ToInt64(value.Key) : 0;
            }
        }

        private EventCodeSuggestionProvider __eventCodeSuggestionProvider;
        public EventCodeSuggestionProvider EventCodeSuggestionProvider {
            get { return __eventCodeSuggestionProvider ?? (__eventCodeSuggestionProvider = new EventCodeSuggestionProvider()); }
        }
        #endregion "getters and setters"

        public UcTravelPackageViewModel() {
            __repository = new ShareRepository();
            IsEnable = true;

            this.LoadData();
        }

        private async void LoadData() {
            List<Option> _travelPackageLst = null;
            List<Option> _eventCodeLst = null;

            await Task.Factory.StartNew(() => {
                Parallel.Invoke(
                    () => _travelPackageLst = LoadTravelPackageLst(),
                    () => _eventCodeLst = LoadEventCode(),
                    () => this.EventCodeSuggestionProvider.LoadData());
            });

            TravelPackageLst = _travelPackageLst;
            EventCodeLst = _eventCodeLst;
            this.SelectedEventCode = this.EventCodeLst?.FirstOrDefault(item => item.Key == this.wEventCodeRid.ToString());
        }

        private List<Option> LoadTravelPackageLst() {
            List<Option> _travelPackageLst = new List<Option>();
            var _rt = new GetTravelPackageList_ShareRt() { pStatus = 'P', bIp = LoginInfo.wCurrentIp };
            var _rp = __repository.GetTravelPackageList(_rt);
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                _travelPackageLst.Add(new Option { Title = string.Empty, Key = " " });
                _travelPackageLst.AddRange(_rp.wLst.Select(result => new Option { Title = result.wRefNo, Key = result.RowID.ToString() }));
            }

            return _travelPackageLst;
        }

        private List<Option> LoadEventCode() {
            var _eventCodeLst = new List<Option>() { new Option { Title = string.Empty, Key = " " } };
            var _rt = new GetEventCodeList_ShareRt() { pStatus = string.Empty, pLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp };
            var _rp = __repository.GetEventCodeList(_rt);
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                _eventCodeLst.AddRange(_rp.wLst.Where(item => item.wStatus == 'A').Select(result => new Option { Title = result.wEventCode + " - " + result.Name, Key = result.RowID.ToString() }));
            }

            return _eventCodeLst;
        }
    }
}