using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;

namespace RollsMary.Place.ViewModel {
    public class PlaceManagementViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {

            base.Cleanup();

            /*****一定要加***********************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PlaceManagementViewModel>(TypeKey);
            /************************************************/
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PLACEMANAGEMENT;

            base.Set_ViewModel();
        }

        #region private properties
        private Service.IPlaceRepository __repository;

        public RelayCommand ShowFilterCommand { get; private set; }
        public RelayCommand SearchCommand { get; private set; }
        //public RelayCommand<bool> ShowSubCustomer_Command { get; private set; }

        #endregion

        public PlaceManagementViewModel(IPlaceRepository pRepository) {
            __repository = pRepository;

            ShowFilterCommand = new RelayCommand(ShowFilter);
            SearchCommand = new RelayCommand(OnSearch);

            //ShowSubCustomer_Command = new RelayCommand<object>((param) => ShowSubCustomer(param));

        }

        #region getters and setters
        private SearchPanelV2ViewModel __spvmV2;
        public SearchPanelV2ViewModel SearchPanelV2VM {
            get {
                if (__spvmV2 == null) {
                    __spvmV2 = new SearchPanelV2ViewModel("GetCustomerAgentCodeIn_MDD");
                }
                return __spvmV2;
            }
        }

        private int __MeetPlayerInt = 0;
        public int MeetPlayerInt {
            get { return __MeetPlayerInt; }
            set {
                Set(() => MeetPlayerInt, ref __MeetPlayerInt, value);
            }
        }

        private bool __IsShowFilter = false;
        public bool IsShowFilter {
            get { return __IsShowFilter; }
            set {
                Set(() => IsShowFilter, ref __IsShowFilter, value);
            }
        }



        private int __OPCount = 0;
        public int OPCount {
            get { return __OPCount; }
            set {
                Set(() => OPCount, ref __OPCount, value);
            }
        }

        private int __TelBCount = 0;
        public int TelBCount {
            get { return __TelBCount; }
            set {
                Set(() => TelBCount, ref __TelBCount, value);
            }
        }

        private List<CustomerWinLossItem> __CustomerWinLossLst;
        public List<CustomerWinLossItem> CustomerWinLossLst {
            get { return __CustomerWinLossLst; }
            set {
                Set(() => CustomerWinLossLst, ref __CustomerWinLossLst, value);
            }
        }

        private List<CustomerListItem> __CustomerLst;
        public List<CustomerListItem> CustomerLst {
            get { return __CustomerLst; }
            set {
                Set(() => CustomerLst, ref __CustomerLst, value);
            }
        }



        private ObservableCollection<Option> _PlaceManagementTypeLst;

        public ObservableCollection<Option> PlaceManagementTypeLst {
            get {
                if (_PlaceManagementTypeLst == null) {
                    _PlaceManagementTypeLst = new ObservableCollection<Option>(Share.Global.OptionLst.PlaceManagementTypeLst.OptionsAll);

                }
                return _PlaceManagementTypeLst;
            }
        }


        private UcComboCheckBoxViewModel _UcComboCheckBoxVM;
        public UcComboCheckBoxViewModel UcComboCheckBoxVM {
            get {
                if (_UcComboCheckBoxVM == null) {
                    _UcComboCheckBoxVM = new UcComboCheckBoxViewModel(); ;
                }
                return _UcComboCheckBoxVM;
            }


            set {
                Set(() => UcComboCheckBoxVM, ref _UcComboCheckBoxVM, value);
            }
        }


        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    UcCompanyVM.IsShowAllLocation = UcCompanyVM.IsShowComp = UcCompanyVM.IsShowCurrCode = UcCompanyVM.IsShowLocation = false;
                    UcCompanyVM.IsShowDropDownComp = true;
                    UcCompanyVM.wCompNo = 0;
                    _UcCompanyVM.wCurrCode = LoginInfo.wCurrCode;
                }
                return _UcCompanyVM;
            }
        }

        private UcCompanyViewModel _UcCurrCodeVM;

        public UcCompanyViewModel UcCurrCodeVM {
            get {
                if (_UcCurrCodeVM == null) {
                    _UcCurrCodeVM = new UcCompanyViewModel();

                    _UcCurrCodeVM.IsShowLocation = false;
                    _UcCurrCodeVM.IsShowComp = false;
                    _UcCurrCodeVM.IsShowCage = false;
                    _UcCurrCodeVM.IsShowDropDownComp = true;
                    _UcCurrCodeVM.IsShowAllCurrency = false;
                    _UcCurrCodeVM.IsShowCurrCode = true;
                    _UcCurrCodeVM.wCompNo = LoginInfo.wCompNo;
                    _UcCurrCodeVM.wCurrCode = LoginInfo.wCurrCode;
                }
                return _UcCurrCodeVM;
            }
        }


        private UcDateViewModel _UcDateVM;

        public UcDateViewModel UcDateVM {
            get {
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowDate = true;
                    _UcDateVM.wDate = DateTime.Now;
                }
                return _UcDateVM;
            }
        }

        private UcListViewModel _UcStatusVM;

        public UcListViewModel UcStatusVM {
            get {
                if (_UcStatusVM == null) {


                    _UcStatusVM = new UcListViewModel() {
                        ItemList = Share.Global.OptionLst.RollStatusOptLst.OptionsAll,
                        ShowType = UcListShowType.ComboBox,
                        ItemListName = Lang.txtStatus,
                        IsShowText = true
                    };

                }

                return _UcStatusVM;

            }

        }

        private RelayCommand<string> __Base_PopPageCommand;
        public RelayCommand<string> Base_PopPageCommand {
            get {
                if (__Base_PopPageCommand == null) {
                    __Base_PopPageCommand = new RelayCommand<string>((param) => CreatePopup_AgentSummary(param));
                }
                return __Base_PopPageCommand;
            }
        }


        private RelayCommand<object> __ShowSubCustomerCommand;
        public RelayCommand<object> ShowSubCustomerCommand {
            get {
                if (__ShowSubCustomerCommand == null) {
                    __ShowSubCustomerCommand = new RelayCommand<object>((param) => OnShowSubCustomer(param));
                }
                return __ShowSubCustomerCommand;
            }
        }



        #endregion

        public override void Preload() {

            LoadWinLoss();
            //LoadCustomer();
            LoadList();
            UcComboCheckBoxVM.ItemList = Share.Global.OptionLst.AgentCardTypeLst.Options;


            base.Preload();
        }

        public void LoadData() {


        }

        public void OnSearch() {

            LoadCustomer();
        }

        public void ShowFilter() {

            IsShowFilter = !IsShowFilter;
        }

        public void OnShowSubCustomer(object pData) {



            ((CustomerDataItem)pData).IsShowSubCustomer = ((CustomerDataItem)pData).IsShowSubCustomer != true ? true : false;

        }


        public void LoadWinLoss() {

            this.MeetPlayerInt = 0;
            this.OPCount = 0;
            this.TelBCount = 0;

            List<CustomerWinLossItem> _lst = new List<CustomerWinLossItem>();


            List<CustomerWinLossDataItem> _lstItem = new List<CustomerWinLossDataItem>();
            _lstItem.Add(new CustomerWinLossDataItem {
                wTitle = Lang.wFullDay,
                wValue = "0"

            });


            _lst.Add(new CustomerWinLossItem {
                wTitle = Lang.txtAllDayCustomer,
                wBackColor = "#347bcc",
                CustomerWinLossDataItemList = _lstItem

            });

            this.CustomerWinLossLst = _lst;



        }

        private async void LoadCustomer() {

            try {
                GetRollTranInForPlaceByCageV2Rt _rt = new GetRollTranInForPlaceByCageV2Rt() {
                    //EXEC [spq].[GetRollTranInForPlaceByCageV2] 10,'1000000001',N'',N'',N'','2017-12-31 00:00:00',0
                    pCompNo = UcCompanyVM.wCompNo,
                    pCageCodeIn = UcCompanyVM.wCageCodeIn,
                    pDate = UcDateVM.wDate.Value,
                    pLineGrp = LoginInfo.wLineGrp,
                    //pPlaceExcludeLineGrp = LoginInfo.
                    pShowOffline = UcStatusVM.SelectedValue,
                    pRowID = 0

                };
                GetRollTranInForPlaceByCageV2Rp _u = await __repository.GetRollTranInForPlaceByCageV2(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst == null) {
                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    } else {
                        List<CustomerListItem> _lst = new List<CustomerListItem>();
                        List<CustomerDataItem> _datalst = new List<CustomerDataItem>();



                        foreach (var item in _u.wLst.Take(2)) {


                            _datalst.Add(new CustomerDataItem {
                                IsShowSubCustomer = false,
                                RowID = item.RowID,
                                GetRollTranInForPlaceByCageV2Data = item
                            });



                        }


                        _lst.Add(new CustomerListItem {
                            wTitle = "",
                            CustomerDataLst = _datalst


                        });

                        this.CustomerLst = _lst;

                        RaisePropertyChanged("CustomerLst");

                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }








        }

        private void LoadList() {


        }





    }





    public class CustomerWinLossItem {
        public string wTitle { get; set; }
        public string wBackColor { get; set; }
        public List<CustomerWinLossDataItem> CustomerWinLossDataItemList { get; set; }
    }
    public class CustomerWinLossDataItem {
        public string wTitle { get; set; }
        public string wValue { get; set; }

    }



    //Level 1
    public class CustomerListItem {
        public string wTitle { get; set; }
        public string wListID { get; set; }
        public List<CustomerDataItem> CustomerDataLst { get; set; }

    }

    //Level2

    public class CustomerDataItem : INotifyPropertyChanged {

        private bool _IsShowSubCustomer;
        public bool IsShowSubCustomer {
            get { return _IsShowSubCustomer; }
            set {
                _IsShowSubCustomer = value;
                OnPropertyChanged("IsShowSubCustomer");
            }
        }

        public long RowID { get; set; }

        public GetRollTranInForPlaceByCageV2Result GetRollTranInForPlaceByCageV2Data { get; set; }

        public List<GetCustWinLossTranByCompV2Result> GetCustWinLossTranByCompV2Lst { get; set; }


        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }

    }


}
