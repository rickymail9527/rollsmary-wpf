using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;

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
            //LoadTravelPackageLst();
            base.Set_ViewModel();
        }

        #region "getters and setters"

        private bool __isIntState = true;

        public bool IsInitState {
            get { return __isIntState; }
            set { Set(() => IsInitState, ref __isIntState, value); }
        }

        private bool __isTravelPackageVisible;

        public bool IsTravelPackageVisible {
            get { return __isTravelPackageVisible; }
            set {
                Set(() => IsTravelPackageVisible, ref __isTravelPackageVisible, value);
            }
        }

        private long __wEventCodeRid;

        public long wEventCodeRid {
            get { return this.__wEventCodeRid; }
            set {
                if(Set(() => wEventCodeRid, ref __wEventCodeRid, value)){
                    this.SelectedEventCode = this.EventCodeLst?.FirstOrDefault(item => item.Key == this.wEventCodeRid.ToString());
                }
            }
        }

        private List<Option> __eventCodeLst;

        public List<Option> EventCodeLst {
            get { return this.__eventCodeLst; }
            set {
                Set(() => EventCodeLst, ref __eventCodeLst, value);
            }
        }

        private bool __isEnable;

        public bool IsEnable {
            get { return this.__isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
            }
        }

        private bool __isUseTravelPackage;

        public bool IsUseTravelPackage {
            get { return this.__isUseTravelPackage; }
            set {
                Set(() => IsUseTravelPackage, ref __isUseTravelPackage, value);
            }
        }

        private string __wTravePkgRid;

        public string wTravePkgRid {
            get { return this.__wTravePkgRid; }
            set {
                Set(() => wTravePkgRid, ref __wTravePkgRid, value);
                IsUseTravelPackage = (!string.IsNullOrWhiteSpace(value) ? Convert.ToInt64(value) : 0) > 0;
            }
        }

        private List<Option> __travelPackageLst;

        public List<Option> TravelPackageLst {
            get { return __travelPackageLst; }
            set {
                Set(() => TravelPackageLst, ref __travelPackageLst, value);
            }
        }

        private string __eventCodeText;

        public string EventCodeText {
            get { return __eventCodeText; }
            set {
                Set(() => EventCodeText, ref __eventCodeText, value);
            }
        }

        private Option __selectedEventCode;

        public Option SelectedEventCode {
            get { return this.__selectedEventCode; }
            set {
                Set(() => SelectedEventCode, ref __selectedEventCode, value);
                wEventCodeRid = value != null ? Convert.ToInt64(value.Key) : 0;
            }
        }

        #endregion "getters and setters"

        #region private methods

        private void LoadTravelPackageLst() {
            List<Option> _travelPackageLst = new List<Option>();
            GetTravelPackageList_ShareRt _rt = new GetTravelPackageList_ShareRt() {
                pStatus = 'P'
            };
            GetTravelPackageList_ShareRp _u = __repository.GetTravelPackageList(_rt);
            if (_u != null && _u.wLst != null && _u.wLst.Length > 0) {
                _travelPackageLst.Add(new Option { Title = string.Empty, Key = " " });
                foreach (GetTravelPackageListResult result in _u.wLst) {
                    _travelPackageLst.Add(new Option { Title = result.wRefNo, Key = result.RowID.ToString() });
                }
            }
            TravelPackageLst = _travelPackageLst;
        }

        private async void LoadEventCode() {
            List<Option> _eventCodeLst = new List<Option>();
            _eventCodeLst.Add(new Option { Title = string.Empty, Key = " " });
            GetEventCodeList_ShareRp _rp = await __repository.GetEventCodeListAsync(new GetEventCodeList_ShareRt() { pStatus = string.Empty, pLangCd = LoginInfo.wUsrSysLang });
            if (_rp.msg.Equals("OK") && _rp.wRecordCount > 0 && _rp.wLst.Count() > 0) {
                foreach (GetEventCodeListResult result in _rp.wLst.Where(item => item.wStatus == 'A'))
                    _eventCodeLst.Add(new Option { Title = result.wEventCode + " - " + result.Name, Key = result.RowID.ToString() });
            }
            EventCodeLst = _eventCodeLst;

            this.SelectedEventCode = this.EventCodeLst?.FirstOrDefault(item => item.Key == this.wEventCodeRid.ToString());
        }

        #endregion private methods

        public UcTravelPackageViewModel() {
            __repository = new ShareRepository();
            IsEnable = true;
            LoadTravelPackageLst();
            LoadEventCode();
        }
    }
}