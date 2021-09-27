using GalaSoft.MvvmLight.Command;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Model;
using RollsMary.CreditControl.View;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.CreditControl.ViewModel.UserControls {
    public class Agent_V3ViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<Agent_V3ViewModel>(TypeKey);
        }

        public delegate void AgentChangeHandler(object sender, EventArgs e);
        public event AgentChangeHandler AgentChange;

        public int AllDataCount = 0;
        public int AllDataCurr = 0;
        private int _LoadRecourdCount = 20;

        //Data Binding
        private ObservableCollection<GetCreditControlAgentListByFilterSetResult> _AgentListFull = new ObservableCollection<GetCreditControlAgentListByFilterSetResult>();
        public ObservableCollection<GetCreditControlAgentListByFilterSetResult> AgentListFull {
            get { return _AgentListFull; }
            set {
                Set(() => AgentListFull, ref _AgentListFull, value);
                AllDataCount = value.Count();
                AllDataCurr = 0;
                //AgentList = new ObservableCollection<GetCreditControlAgentListByFilterSetResult>();

                AgentList = _AgentListFull;
                RaiseProperty();

                //AddAllAgentData(_LoadRecourdCount);
            }
        }

        private ObservableCollection<GetCreditControlAgentListByFilterSetResult> _AgentList = new ObservableCollection<GetCreditControlAgentListByFilterSetResult>();
        public ObservableCollection<GetCreditControlAgentListByFilterSetResult> AgentList {
            get { return _AgentList; }
            set { Set(() => AgentList, ref _AgentList, value); }
        }

        private GetCreditControlAgentListByFilterSetResult _AgentItem;
        public GetCreditControlAgentListByFilterSetResult AgentItem {
            get { return _AgentItem; }
            set {
                Set(() => AgentItem, ref _AgentItem, value);
                //AgentItemChange(AgentItem, new EventArgs());
            }
        }

        private Char _SubsidiaryMode;
        public Char SubsidiaryMode {
            get { return _SubsidiaryMode; }
            set {
                Set(() => SubsidiaryMode, ref _SubsidiaryMode, value);
            }
        }

        private ICommand _LoadRecord;
        public ICommand LoadRecord {
            get {
                if (_LoadRecord == null) {
                    _LoadRecord = new RelayCommand(() => AddAllAgentData(AllDataCurr + _LoadRecourdCount));
                }
                return _LoadRecord;
            }
        }

        private RelayCommand<object> _PopPageCommand;
        public RelayCommand<object> PopPageCommand {
            get {
                if (_PopPageCommand == null) {
                    _PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));
                }
                return _PopPageCommand;
            }
        }

        private void AddAllAgentData(int pRecordCount) {
            if (pRecordCount != AllDataCount + _LoadRecourdCount) {
                if (pRecordCount > AllDataCount)
                    pRecordCount = AllDataCount;

                foreach (GetCreditControlAgentListByFilterSetResult item in _AgentListFull.Skip(AllDataCurr).Take(_LoadRecourdCount).ToList()) {
                    AgentList.Add(item);
                }
                AllDataCurr = pRecordCount;
                RaiseProperty();
            }
        }

        private Visibility _VisStatus = Visibility.Visible;
        public Visibility VisStatus { get { return _VisStatus; } set { Set(() => VisStatus, ref _VisStatus, value); } }

        private void RaiseProperty() {
            this.RaisePropertyChanged("AgentList");
        }

        private void Pop_Page(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();
            string _pAgentCodeIn = (pValue as object[])[1].ToString();

            switch (_pPage) {
                case "AgentSummary":
                    CreatePopup_AgentSummary(_pAgentCodeIn);
                    break;
                case "IOUOutstanding_ALL":
                    CreatePopup(typeof(CCAgentIOUOsView), "", new AgentCreditControlModel() { bAgentCodeIn = _pAgentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N', pOverdueOnly = 'N', pPenaltyOnly = 'N', pBadDebtOnly = 'B' }, true);
                    break;
                case "IOUOutstanding_Overdue":
                    CreatePopup(typeof(CCAgentIOUOsView), "", new AgentCreditControlModel() { bAgentCodeIn = _pAgentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N', pOverdueOnly = 'Y', pPenaltyOnly = 'N', pBadDebtOnly = 'B' }, true);
                    break;
                case "IOUOutstanding_Penalty":
                    CreatePopup(typeof(CCAgentIOUOsView), "", new AgentCreditControlModel() { bAgentCodeIn = _pAgentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N', pPenaltyOnly = 'Y' }, true);
                    break;
                case "Credit":
                    CreatePopup(typeof(CCAgentCreditView), "", new AgentCreditControlModel() { bAgentCodeIn = _pAgentCodeIn, wStatus = 'O' }, true);
                    break;
                case "IOUOutstanding_TtlStore":
                    CreatePopup(typeof(CCAgentStoreView), "", new AgentCreditControlModel() { bAgentCodeIn = _pAgentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N' }, true);
                    break;
                case "IsFreezed":
                    CreatePopup(typeof(CCAgentFreezeView), "", new AgentCreditControlModel() { bAgentCodeIn = _pAgentCodeIn, pIsFreezed = 'Y' }, true);
                    break;
                case "CCContact":
                    Check_ActionCodeProcess("INSERT", new ModelBase() { bRowID = -1, bAgentCodeIn = _pAgentCodeIn }, "CREDITCONTROLLST_CONTACT");
                    break;
                case "CreditControlV2":
                    AgentChange(_pAgentCodeIn, new EventArgs());
                    //CreatePopup(typeof(CreditControlDtlView).Module.Name,
                    //	typeof(CreditControlDtlView).FullName,
                    //	"CREDIT_CONTROL_V2_VIEW",
                    //	new ModelBase() { bRowID = -1, bAgentCodeIn = _pAgentCodeIn },
                    //	true);
                    break;
                case "CCAgentReturn":
                    CreatePopup(typeof(View.Popup.PopupCreditControlListV3View), "", new ModelBase() { bAgentCodeIn = _pAgentCodeIn }, true);
                    break;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "CREDITCONTROLLST_CONTACT":
                    if (pActionType == "INSERT") {
                        CreatePopup(typeof(CreditControlContactView).Module.Name,
                        typeof(CreditControlContactView).FullName,
                        "CREDIT_CONTROL_CONTACT_VIEW",
                        pParam,
                        true,
                        ActionType.INSERT);
                    }
                    break;
            }
            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }

        private bool __IsTotal = false;
        public bool IsTotal {
            get { return __IsTotal; }
            set {
                Set(() => IsTotal, ref __IsTotal, value);

                this.RaisePropertyChanged("Title1");
                this.RaisePropertyChanged("Title2");
                this.RaisePropertyChanged("Title3");
                this.RaisePropertyChanged("Title4");
                this.RaisePropertyChanged("Title5");
                this.RaisePropertyChanged("Title6");
            }
        }

        private char __IsBadDebtOnly = 'N';
        public char IsBadDebtOnly {
            get { return __IsBadDebtOnly; }
            set {
                Set(() => IsBadDebtOnly, ref __IsBadDebtOnly, value);
            }
        }

        public string Title1 { get { return IsTotal ? Lang.wTotalCreditDebit : Lang.global_txtSpecialIOULoan; } }
        public string Title2 { get { return IsTotal ? Lang.txtTtl + Lang.wCashChip_ToNew : Lang.wCashChip_ToNew; } }
        public string Title3 { get { return IsTotal ? Lang.txtTtl + Lang.wOverdueAmt : Lang.wOverdueAmt; } }
        public string Title4 { get { return IsTotal ? Lang.txtTtl + Lang.txtCredit : Lang.txtCredit; } }
        public string Title5 { get { return IsTotal ? Lang.txtTtl + Lang.wAlmostDue : Lang.wAlmostDue; } }
        public string Title6 { get { return IsTotal ? Lang.txtTtl + Lang.wPenalty : Lang.wPenalty; } }

    }



}