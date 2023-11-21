using GalaSoft.MvvmLight.Command;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;

namespace RollsMary.Poker.ViewModel.Popup {
    public class PopupPokerAddCustViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private IPokerRepository __repository;

        public PopupPokerAddCustViewModel(IPokerRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPPOKERADDCUST;

            base.Set_ViewModel();
        }

        public override void Preload() {

            base.Preload();
            LoadData();
        }

        private async void LoadData() {
            try {

            } catch (Exception) {

                throw;

            } finally {
                IsBusy = false;
            }
        }

        #region UC
        #endregion

        #region Command
        protected RelayCommand __SubmitCommand;
        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(() => Submit())
                       );
            }
        }

        protected RelayCommand __CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }
        #endregion

        #region Data Binding
        private string __CustType;
        public string CustType {
            get {
                return __CustType;
            }
            set {
                Set(() => CustType, ref __CustType, value);
                IsCust = value == "CUST" ? true : false;
                if (CustRID == 0 && CustType == "WALKIN") {
                    CustIDNo = "";
                    CustIDType = "";
                }
            }
        }

        private string __CustIDType;
        public string CustIDType {
            get {
                return __CustIDType;
            }
            set {
                Set(() => CustIDType, ref __CustIDType, value);
            }
        }

        private string __CustIDNo;
        public string CustIDNo {
            get {
                return __CustIDNo;
            }
            set {
                Set(() => CustIDNo, ref __CustIDNo, value);
            }
        }


        private string __CustCName;
        public string CustCName {
            get {
                return __CustCName;
            }
            set {
                Set(() => CustCName, ref __CustCName, value);
            }
        }

        private string __CustNickName;
        public string CustNickName {
            get {
                return __CustNickName;
            }
            set {
                Set(() => CustNickName, ref __CustNickName, value);
            }
        }

        private string __CustRemark;
        public string CustRemark {
            get {
                return __CustRemark;
            }
            set {
                Set(() => CustRemark, ref __CustRemark, value);
            }
        }

        private bool __IsAddNewCust = false;
        public bool IsAddNewCust {
            get {
                return __IsAddNewCust;
            }
            set {
                Set(() => IsAddNewCust, ref __IsAddNewCust, value);
            }
        }

        private long __CustRID;
        public long CustRID {
            get {
                return __CustRID;
            }
            set {
                Set(() => CustRID, ref __CustRID, value);
                if (CustRID == 0) {
                    IsAddNewCust = true;
                } else {
                    IsAddNewCust = false;
                }
            }
        }

        private bool __IsCust;
        public bool IsCust {
            get {
                return __IsCust;
            }
            set {
                Set(() => IsCust, ref __IsCust, value);
            }
        }
        #endregion

        #region Event
        #endregion

        #region Function
        public void Submit() {
            GetPitTranCustList_PokerResult _NewCustData = new GetPitTranCustList_PokerResult();
            _NewCustData.CustType = CustType;
            _NewCustData.IDNo = CustIDNo;
            _NewCustData.IDType = CustIDType;
            _NewCustData.CName = CustCName;
            _NewCustData.NickName = CustNickName;
            _NewCustData.CustRemark = CustRemark;
            _NewCustData.ReferRID = 0;
            ParamOut = new ModelBase() { bData = _NewCustData, bFunctionCd = ViewModelCode.POPUPPOKERADDCUST };
            base.Run_CloseCommand(PopupResultType.Success);
        }
        public override void PopupClose(bool pResult = false) {
            base.PopupClose(pResult);
        }

        #endregion

        //Cleanup Action
        public override void Cleanup() {
            base.Cleanup();
        }
    }
}
