using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.ViewModel.DeptRequestRoom;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace CRM.Booking.ViewModel {
    public class CashTransferRefundLstViewModel : ViewModelBase {

        #region PRIVATE VARIABLES
        private string __refNo;
        private string __inAgentCodeIn;
        private string __outAgentCodeIn;
        private DateTime? __crtFmDate;
        private DateTime? __crtToDate;
        private string __cashTransferFmDate;
        private DateTime? __transferFmDate;
        private DateTime? __transferToDate;
        private string __status;

        private readonly IBookingRepository __repository = new BookingRepository();
        private List<GetCashTransferRefundLstResult> __refundLst = new List<GetCashTransferRefundLstResult>();
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private PageNavigatorViewModel __pageVM;
        public PageNavigatorViewModel PageVM {
            get {
                if (__pageVM == null) {
                    __pageVM = new PageNavigatorViewModel { PageSize = 15 };
                    __pageVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case nameof(__pageVM.PageSize):
                                //this.FilterButton_Click(null, null);
                                break;
                            case nameof(__pageVM.PageNum):
                                this.LoadData();
                                break;
                            default:
                                break;
                        }
                    };

                }

                return __pageVM;
            }
        }

        private DataList<GetCashTransferRefundLstResult> __cashTransferRefundLstData;
        public DataList<GetCashTransferRefundLstResult> CashTransferRefundLstData {
            get { return __cashTransferRefundLstData; }
            set { Set(() => CashTransferRefundLstData, ref __cashTransferRefundLstData, value); }
        }
        #endregion PROPERTY

        #region GETTERS AND SETTERS
        private RelayCommand<string> __Base_PopPageCommand;
        public RelayCommand<string> Base_PopPageCommand {
            get {
                if (__Base_PopPageCommand == null) {
                    __Base_PopPageCommand = new RelayCommand<string>((param) => CreatePopup_AgentSummary(param));
                }
                return __Base_PopPageCommand;
            }
        }
        #endregion GETTERS AND SETTERS

        #region CONSTRUCTOR
        public CashTransferRefundLstViewModel() {

        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Preload() {
            base.Preload();

            LoadData();
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            //OnDeleteDataAsync(pParam.bData as GetCashTransferLstResult);
        }

        public override void Run_AddCommand() {
            //base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            //base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            //base.Run_SearchCommand();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CASHTRANSFERREFUNDLST;
            ModuleTitle = "CASHTRANSFERREFUNDLST";
            TitleName = Lang.typeCASHTRANSFERREFUNDLST_Core;
            base.Set_ViewModel();

        }
        #endregion OVERRIDE

        #region PRIVATE FUNCTIONS
        private async void LoadData() {
            try {
                GetCashTransferRefundLstRt _rt = new GetCashTransferRefundLstRt() {
                    pRefNo = __refNo,
                    pInAgentCodeIn = __inAgentCodeIn,
                    pOutAgentCodeIn = __outAgentCodeIn,
                    pCrtFmDate = __crtFmDate,
                    pCrtToDate = __crtToDate,
                    pCashTransferRefNo = __cashTransferFmDate,
                    pTransferFmDate = __transferFmDate,
                    pTransferToDate = __transferToDate,
                    pStatus = __status
                };

                GetCashTransferRefundLstRp _u = await Task.Factory.StartNew(() => __repository.GetCashTransferRefundLst(_rt));
                CashTransferRefundLstData = new DataList<GetCashTransferRefundLstResult>();

                if (_u.msg == "OK") {
                    if (_u.wLst?.Length > 0) {
                        List<GetCashTransferRefundLstResult> _lst = _u.wLst.ToList();
                        CashTransferRefundLstData = new DataList<GetCashTransferRefundLstResult>(_lst);
                        __pageVM.TotalRecord = CashTransferRefundLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        __pageVM.TotalRecord = 0;
                        if (CashTransferRefundLstData != null)
                            CashTransferRefundLstData.Clear();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }

        }
        #endregion PRIVATE FUNCTIONS
    }
}

