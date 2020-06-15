using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Share.Global.Constants;
using CRM.Share.Global.OptionLst;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    /// <summary>
    /// CRM > 船票預訂 > 船票訂務 > To Settle 船票紀錄
    /// </summary>
    public class BookingFerryTicketsAllotmentViewModel : ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__spvm != null) {
                __spvm.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingFerryTicketsAllotmentViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IBookingRepository __repository;
        private string TicketType = "";
        #endregion private properties


        public BookingFerryTicketsAllotmentViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
            TicketAllotmentLst = new List<GetBookingFerryTicketsAllotmentLstResult>();
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGFERRYTICKETALLOTMENT;
            ModuleTitle = "BOOKINGFERRYTICKETALLOTMENT";
            TitleName = Lang.typeBOOKINGFERRYTICKETALLOTMENT_Core;
            wHeaderTitle = TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, false);

            //Default Service Counter
            __spvm.UcList3VM.SelectedValue = LoginInfo.wServiceCounterRid.ToString();

            TicketType = (ParamIn.bData as GetAllotmentsofFerryRecordResult).wTicketTypeCode;
            LoadData(TicketType);

            IsInitState = false;
            base.Preload();
        }

        #region Command

        private ICommand _isSelect;
        public ICommand isSelect {
            get {
                if (_isSelect == null) {
                    _isSelect = new RelayCommand<object>((param) => SelectedData(param));
                }
                return _isSelect;
            }

        }
        #endregion

        private void SelectedData(object pRecord) {
            GetBookingFerryTicketsAllotmentLstResult result = (GetBookingFerryTicketsAllotmentLstResult)pRecord;
            if (TicketAllotmentLst.Contains(result) == false) {
                TicketAllotmentLst.Add(result);
            } else if (TicketAllotmentLst.Contains(result) == true) {
                TicketAllotmentLst.Remove(result);
            }

        }

        private bool _IsReturnBusy = false;
        public bool IsReturnBusy {
            get { return _IsReturnBusy; }
            set { Set(() => IsReturnBusy, ref _IsReturnBusy, value); }
        }

        #region Data Binding
        private ObservableCollection<GetBookingFerryTicketsAllotmentLstResult> __lvData;

        public ObservableCollection<GetBookingFerryTicketsAllotmentLstResult> lvData {
            get { return __lvData; }
            set { Set(() => lvData, ref __lvData, value); }
        }

        private List<GetBookingFerryTicketsAllotmentLstResult> __ticketAllotmentLst;

        public List<GetBookingFerryTicketsAllotmentLstResult> TicketAllotmentLst {
            get { return __ticketAllotmentLst; }
            set { Set(() => TicketAllotmentLst, ref __ticketAllotmentLst, value); }
        }

        private ObservableCollection<Option> _statusLst;

        public ObservableCollection<Option> StatusLst {
            get { return this._statusLst; }
            set {
                Set(() => StatusLst, ref _statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private ObservableCollection<Option> _counterLst;

        public ObservableCollection<Option> CounterLst {
            get { return this._counterLst; }
            set {
                Set(() => CounterLst, ref _counterLst, value);
                RaisePropertyChanged("CounterLst");
            }
        }

        private ObservableCollection<Option> __compLineGrpLst;

        public ObservableCollection<Option> CompLineGrpLst {
            get { return this.__compLineGrpLst; }
            set {
                Set(() => CounterLst, ref __compLineGrpLst, value);
                RaisePropertyChanged("CompLineGrpLst");
            }
        }

        private string __wHeaderTitle;
        public string wHeaderTitle {
            get {
                return __wHeaderTitle;
            }
            set {
                Set(() => wHeaderTitle, ref __wHeaderTitle, value);
            }
        }

        private bool __isSelectedItem;

        public bool IsSelectedItem {
            get {
                return __isSelectedItem;
            }
            set {
                Set(() => IsSelectedItem, ref __isSelectedItem, value);
            }
        }

        private DataList<Option> __routeLst;
        public DataList<Option> RouteLst {
            get { return __routeLst; }
            set {
                Set(() => RouteLst, ref __routeLst, value);
            }
        }

        private DataList<Option> __ticketTypeLst;
        public DataList<Option> TicketTypeLst {
            get { return __ticketTypeLst; }
            set {
                Set(() => TicketTypeLst, ref __ticketTypeLst, value);
            }
        }

        #endregion

        #region Function
        private async void LoadData(string pTicketType) {
            IsBusy = true;
            try {

                GetBookingFerryTicketsAllotmentLstRt _rt = new GetBookingFerryTicketsAllotmentLstRt() {
                    pRouteRid = Convert.ToInt64(string.IsNullOrEmpty(__spvm.UcList1VM.Key) || __spvm.UcList1VM.Key == " " ? "0" : __spvm.UcList1VM.Key),
                    pCounterRid = Convert.ToInt64(string.IsNullOrEmpty(__spvm.UcList3VM.Key) ? "0" : __spvm.UcList3VM.Key),
                    pFromTicketNo = __spvm.wText1 ?? "",
                    pToTicketNo = __spvm.wText2 ?? "",
                    pTicketType = pTicketType,
                    pLangCd = LoginInfo.wUsrSysLang,
                    pPageNum = 1,
                    pPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                var _u = await Task.Factory.StartNew(() => __repository.GetBookingFerryTicketsAllotmentLst(_rt));
                if (_u.msg == "OK") {
                    if (_u.wLst?.Length > 0) {

                        GetBookingFerryTicketsAllotmentLstResult[] _lst = _u.wLst;
                        lvData = new ObservableCollection<GetBookingFerryTicketsAllotmentLstResult>(_lst);

                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }

                    } else {
                        if (lvData != null)
                            lvData.Clear();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        public override bool Before_SaveCommand() {
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            var list = new List<GetBookingFerryTicketsAllotmentLstResult>();
            foreach (var result in TicketAllotmentLst) {
                list.Add(RollsMary.Share.Utils.CastWithPropertyNames<GetBookingFerryTicketsAllotmentLstResult>(result));
            }
            ParamIn.bData = list;
            ParamOut = ParamIn;
            //Run_CloseCommand(true);
            Run_CloseCommand(true);
        }

        public override void Run_SearchCommand() {
            TicketType = __spvm.UcList2VM.Key;
            LoadData(TicketType);
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            TicketType = (ParamIn.bData as GetAllotmentsofFerryRecordResult).wTicketTypeCode;
            LoadData(TicketType);
            base.Run_ResetCommand();
        }

        private void LoadRouteData() {
            var _rt = new GetRouteLstRt {
                pStatus = "A",
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetRouteLst(_rt);

            DataList<Option> _routeList = new DataList<Option>();
            _routeList.Add(new Option { Title = string.Empty, Key = " " });
            if (_rp.msg.Equals("OK") && _rp.wLst?.Length > 0) {
                foreach (var result in _rp.wLst.Where(obj => obj.wVehicle.ToLower().Equals("ferry"))) {
                    if (result.wIsTwoWay == 'Y')
                        _routeList.Add(new Option { Title = result.wRouteFromCode + " - " + result.wRouteFrom + "<->" + result.wRouteToCode + " - " + result.wRouteTo, Key = result.RowID.ToString() });
                    else
                        _routeList.Add(new Option { Title = result.wRouteFromCode + " - " + result.wRouteFrom + "->" + result.wRouteToCode + " - " + result.wRouteTo, Key = result.RowID.ToString() });
                }
                RouteLst = _routeList;
            }
        }

        private void LoadCounterData() {
            IsBusy = true;
            try {
                ObservableCollection<Option> list = new ObservableCollection<Option>();
                list.Add(new Option { Title = string.Empty, Key = "0" });
                if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                    foreach (mServiceCounterModel result in SysInfo.mServiceCounter)
                        list.Add(new Option { Title = result.wCode + '-' + result.wName, Key = result.RowID.ToString() });
                }

                CounterLst = list;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion   

        #region selectAllCommand

        private ICommand _selectAllCommand;
        public ICommand selectAllCommand {
            get {
                if (_selectAllCommand == null) {
                    _selectAllCommand = new RelayCommand<object>((param) => SelectAllCommand(param));
                }
                return _selectAllCommand;
            }
        }

        private bool _isAllSelected;
        public bool IsAllSelected {
            get { return this._isAllSelected; }
            set {
                Set(() => IsAllSelected, ref _isAllSelected, value);
                RaisePropertyChanged("IsAllSelected");
            }
        }

        private void SelectAllCommand(object pRecord) {
            if (lvData != null) {
                lvData = new ObservableCollection<GetBookingFerryTicketsAllotmentLstResult>(lvData.Select(p => { p.wIsSelected = IsAllSelected; return p; }).ToList());

                if (IsAllSelected) {
                    foreach (GetBookingFerryTicketsAllotmentLstResult gr in lvData) {
                        if (TicketAllotmentLst.Contains(gr) == false) {
                            TicketAllotmentLst.Add(gr);
                        }
                    }
                } else {
                    TicketAllotmentLst.Clear();
                }
            }
        }
        #endregion

        #region UC
        private SearchPanelViewModel __spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadCounterData();
                    LoadRouteData();
                    TicketTypeLst = new DataList<Option>(LookupLst.Get(CRMConstant.FerryTicketType));

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.wRoute,
                            pUcList_ItemList = RouteLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList2,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.txtFerryTicketType,
                            pUcList_ItemList = TicketTypeLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList3,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.wSvCtrCode,
                            pUcList_ItemList = CounterLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox,
                        });

                    //__spvm.UcList1VM.wTextMinWidth = 160;
                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.Text1,
                          pSeq = 4,
                          pVisibility = true,
                          pParentPanel = ParentPanel.NormalPanel,
                          pText_Text = Lang.wTicketNo + Lang.txtFrom,
                      });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.Text2,
                          pSeq = 5,
                          pVisibility = true,
                          pParentPanel = ParentPanel.NormalPanel,
                          pText_Text = Lang.wTicketNo + Lang.txtTo,
                      });
                }
                return __spvm;
            }
        }

        #endregion

    }


}
