using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Base.Model;
using RollsMary.Base.View.Popup;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Model;
using RollsMary.CreditControl.Service;
using RollsMary.CreditControl.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;

namespace RollsMary.CreditControl.ViewModel {
    public class CreditControlLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            //_BlackListDataAgentVM.Cleanup();
            //_BookMarkDataAgentVM.Cleanup();
            //_FollowCaseDataAgentVM.Cleanup();
            //_NewCaseDataAgentVM.Cleanup();

            _ComingDataAgentVM.Cleanup();
            _ExpireDataAgentVM.Cleanup();
            _FollowDataAgentVM.Cleanup();
            _AppointmentExpireDataAgentVM.Cleanup();
            _SolutionExpireDataAgentVM.Cleanup();

            _AllDataAgentVM.Cleanup();
            _ucPhotoVM.Cleanup();
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CreditControlLstViewModel>(TypeKey);
        }

        public enum CCTabType {
            ALL,
            //NEWCASE,    // Not use
            //FOLLOWCASE, // Not use
            //BOOKMARK,   // Not use
            //BLACKLIST,  // Not use

            /*
             * 1 即將到期        (-2,-1)
             * 2 已到期          (當天以上)
             * 3 約見            (-2 至當天)
             * 4 跟進日期提示    (當天)
             * 5 方案到期日      (當天)
             */

            COMING,
            EXPIRE,
            APPOINTMENT,
            FOLLOW,
            SOLUTIONEXP

        }

        private CreditControlRepository _repository = new CreditControlRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROLLST;
            ModuleTitle = Lang.typeCREDITCONTROLLST_Core;

            Ext1ActionType = "UPLOAD";
            LabelExt1 = "UPLOAD";
            var uriSource = new Uri(@"/RollsMary.Share;Component/Resources/images/icoUpload.png", UriKind.Relative);
            ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSource);

            base.TitleName = Lang.typeCREDITCONTROLLST_Core;

            base.Set_ViewModel();
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemListName = "",
                        pUcList_ItemList = Share.Global.OptionLst.CreditControlSearchLst.Options
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcList_ItemListName = Lang.wLabel,
                        pUcList_ItemList = Share.Global.OptionLst.CreditControlContactLabelLst.Options, //new List<Share.Models.Option>(Func.Get_ValueSource("CCCONTACTLABEL", false)),
                        pUcList_SelectionMode = SelectionMode.Multiple
                    });


                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox1,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtONLYOVERDUE,
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox2,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtBookMarkCase,
                    });

                    //_spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pControl = SearchControl.CheckBox3,
                    //    pSeq = 4,
                    //    pVisibility = true,
                    //    pParentPanel = ParentPanel.AdvPanel,
                    //    pCheckBox_Text = Lang.txtNotShowHoldComm,
                    //});

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox4,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtHasPlan,
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox5,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtNoPlan,
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox6,
                        pSeq = 5,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtOnlyBadDebt,
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox7,
                        pSeq = 5,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtOnlyFreeze,
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox8,
                        pSeq = 5,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtCreditControlShowAll,
                    });

                    //不達標次數
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange,
                        pSeq = 6,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = Lang.txtFailSolutionCount
                    });

                    //失聯次數
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange2,
                        pSeq = 7,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = Lang.txtDisConnectCount
                    });

                    //約見次數
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange3,
                        pSeq = 8,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = Lang.txtAppointmentCount
                    });

                    //過期天數
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange4,
                        pSeq = 9,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = Lang.txtDaysExp
                    });

                    //無還款天數
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange5,
                        pSeq = 10,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = Lang.txtNoReturnDay
                    });

                    //過期數
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange6,
                        pSeq = 11,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = Lang.wOverdueAmt
                    });

                    //罰息
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange7,
                        pSeq = 12,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = Lang.wPenalty
                    });

                    //約見狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList3,
                        pSeq = 13,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcList_ItemListName = Lang.wAppointmentStatus,
                        pUcList_ItemList = Share.Global.OptionLst.CreditControlAppointmentStatusLst.Options_ALL
                    });

                    //約見日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 14,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pDatePeriod_txtDatePeriod = Lang.wAppointmentDate,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false
                    });

                    //跟進日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod2,
                        pSeq = 15,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pDatePeriod_txtDatePeriod = Lang.txtFollowDate,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false
                    });

                    //方案到期日
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod3,
                        pSeq = 16,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pDatePeriod_txtDatePeriod = Lang.txtSolutionExpire,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false
                    });

                    //過期單比例
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text1,
                        pSeq = 17,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pText_Text = Lang.txtOverdueOrderpercent
                    });

                    //過期數比例
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text2,
                        pSeq = 18,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pText_Text = Lang.txtOverdueAmtpercent
                    });

                    //批額過期日數
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text3,
                        pSeq = 19,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pText_Text = Lang.txtCreditExpDay
                    });


                }
                //Set FunctionCd Before CanConfig
                _spvm.ConfigFuncfionCd = this.FunctionCd;
                _spvm.CanConfig = true;

                return _spvm;
            }
        }

        private UcPhotoViewModel _ucPhotoVM;

        public UcPhotoViewModel UcPhotoVM {
            get {
                if (_ucPhotoVM == null) {
                    _ucPhotoVM = new UcPhotoViewModel("", FileCategory.AGENT.ToString(), "mAgent", 0, FileType.PHOTO.ToString(), true) { };
                    _ucPhotoVM.borderThickness = 0;
                    _ucPhotoVM.ucPhotoHeight = "170";
                    _ucPhotoVM.ucPhotoWidth = "270";
                    _ucPhotoVM.IsShowDefaultPhoto = true;
                }

                return _ucPhotoVM;
            }
        }

        #region Header

        public string _AllTabHeader = string.Format("{0} ({1})", Lang.txtAll, 0);
        public string AllTabHeader { get { return _AllTabHeader; } set { Set(() => AllTabHeader, ref _AllTabHeader, string.Format("{0} ({1})", Lang.txtAll, value)); } }

        //public string _NewCaseTabHeader = string.Format("{0} ({1})", Lang.txtNewCase, 0);
        //public string NewCaseTabHeader { get { return _NewCaseTabHeader; } set { Set(() => NewCaseTabHeader, ref _NewCaseTabHeader, string.Format("{0} ({1})", Lang.txtNewCase, value)); } }

        //public string _FollowCaseTabHeader = string.Format("{0} ({1})", Lang.txtFollowCase, 0);
        //public string FollowCaseTabHeader { get { return _FollowCaseTabHeader; } set { Set(() => FollowCaseTabHeader, ref _FollowCaseTabHeader, string.Format("{0} ({1})", Lang.txtFollowCase, value)); } }

        //public string _BookMarkTabHeader = string.Format("{0} ({1})", Lang.txtBookMarkCase, 0);
        //public string BookMarkTabHeader { get { return _BookMarkTabHeader; } set { Set(() => BookMarkTabHeader, ref _BookMarkTabHeader, string.Format("{0} ({1})", Lang.txtBookMarkCase, value)); } }

        //public string _BlackListTabHeader = string.Format("{0} ({1})", Lang.txtBlackListCase, 0);
        //public string BlackListTabHeader { get { return _BlackListTabHeader; } set { Set(() => BlackListTabHeader, ref _BlackListTabHeader, string.Format("{0} ({1})", Lang.txtBlackListCase, value)); } }

        public string _ComingTabHeader = string.Format("{0} ({1})", Lang.txtComingExpire, 0);
        public string ComingTabHeader { get { return _ComingTabHeader; } set { Set(() => ComingTabHeader, ref _ComingTabHeader, string.Format("{0} ({1})", Lang.txtComingExpire, value)); } }

        public string _ExpireTabHeader = string.Format("{0} ({1})", Lang.txtExpire, 0);
        public string ExpireTabHeader { get { return _ExpireTabHeader; } set { Set(() => ExpireTabHeader, ref _ExpireTabHeader, string.Format("{0} ({1})", Lang.txtExpire, value)); } }

        public string _AppointmentExpireTabHeader = string.Format("{0} ({1})", Lang.txtDate, 0);
        public string AppointmentExpireTabHeader { get { return _AppointmentExpireTabHeader; } set { Set(() => AppointmentExpireTabHeader, ref _AppointmentExpireTabHeader, string.Format("{0} ({1})", Lang.txtDate, value)); } }

        public string _FollowTabHeader = string.Format("{0} ({1})", Lang.txtFollowDate, 0);
        public string FollowTabHeader { get { return _FollowTabHeader; } set { Set(() => FollowTabHeader, ref _FollowTabHeader, string.Format("{0} ({1})", Lang.txtFollowDate, value)); } }

        public string _SolutionExpireTabHeader = string.Format("{0} ({1})", Lang.txtSolutionExpire, 0);
        public string SolutionExpireTabHeader { get { return _SolutionExpireTabHeader; } set { Set(() => SolutionExpireTabHeader, ref _SolutionExpireTabHeader, string.Format("{0} ({1})", Lang.txtSolutionExpire, value)); } }

        #endregion

        #region Data Binding

        private System.Windows.Controls.TabItem _CreditTabItem;
        public System.Windows.Controls.TabItem CreditTabItem {
            get { return _CreditTabItem; }
            set {
                Set(() => CreditTabItem, ref _CreditTabItem, value);
                switch (_CreditTabItem.Name) {
                    case "TabAll":
                        if (_AllDataAgentVM != null) {
                            AgentItemChange(_AllDataAgentVM.AgentItem, new EventArgs());
                        }
                        break;
                        //case "TabNewCase":
                        //    if (_NewCaseDataAgentVM != null) {
                        //        AgentItemChange(_NewCaseDataAgentVM.AgentItem, new EventArgs());
                        //    }
                        //    break;
                        //case "TabFollowCase":
                        //    if (_FollowCaseDataAgentVM != null) {
                        //        AgentItemChange(_FollowCaseDataAgentVM.AgentItem, new EventArgs());
                        //    }
                        //    break;
                        //case "TabBookMark":
                        //    if (_BookMarkDataAgentVM != null) {
                        //        AgentItemChange(_BookMarkDataAgentVM.AgentItem, new EventArgs());
                        //    }
                        //    break;
                        //case "TabBlackList":
                        //    if (_BlackListDataAgentVM != null) {
                        //        AgentItemChange(_BlackListDataAgentVM.AgentItem, new EventArgs());
                        //    }
                        //break;
                }
            }
        }

        #region Tab Binding

        private UserControls.AgentViewModel _AllDataAgentVM;
        public UserControls.AgentViewModel AllDataAgentVM {
            get {
                if (_AllDataAgentVM == null) {
                    _AllDataAgentVM = new UserControls.AgentViewModel();
                    _AllDataAgentVM.AgentItemChange += AgentItemChange;
                }
                return _AllDataAgentVM;
            }
        }


        //private UserControls.AgentViewViewModel _NewCaseDataAgentVM;
        //public UserControls.AgentViewViewModel NewCaseDataAgentVM {
        //    get {
        //        if (_NewCaseDataAgentVM == null) {
        //            _NewCaseDataAgentVM = new UserControls.AgentViewViewModel() { VisStatus = System.Windows.Visibility.Collapsed };
        //            _NewCaseDataAgentVM.AgentItemChange += AgentItemChange;
        //        }
        //        return _NewCaseDataAgentVM;
        //    }
        //}


        //private UserControls.AgentViewViewModel _FollowCaseDataAgentVM;
        //public UserControls.AgentViewViewModel FollowCaseDataAgentVM {
        //    get {
        //        if (_FollowCaseDataAgentVM == null) {
        //            _FollowCaseDataAgentVM = new UserControls.AgentViewViewModel();
        //            _FollowCaseDataAgentVM.AgentItemChange += AgentItemChange;
        //        }
        //        return _FollowCaseDataAgentVM;
        //    }
        //}


        //private UserControls.AgentViewViewModel _BookMarkDataAgentVM;
        //public UserControls.AgentViewViewModel BookMarkDataAgentVM {
        //    get {
        //        if (_BookMarkDataAgentVM == null) {
        //            _BookMarkDataAgentVM = new UserControls.AgentViewViewModel();
        //            _BookMarkDataAgentVM.AgentItemChange += AgentItemChange;
        //        }
        //        return _BookMarkDataAgentVM;
        //    }
        //}


        //private UserControls.AgentViewViewModel _BlackListDataAgentVM;
        //public UserControls.AgentViewViewModel BlackListDataAgentVM {
        //    get {
        //        if (_BlackListDataAgentVM == null) {
        //            _BlackListDataAgentVM = new UserControls.AgentViewViewModel();
        //            _BlackListDataAgentVM.AgentItemChange += AgentItemChange;
        //        }
        //        return _BlackListDataAgentVM;
        //    }
        //}


        private UserControls.AgentViewModel _ComingDataAgentVM;
        public UserControls.AgentViewModel ComingDataAgentVM {
            get {
                if (_ComingDataAgentVM == null) {
                    _ComingDataAgentVM = new UserControls.AgentViewModel();
                    _ComingDataAgentVM.AgentItemChange += AgentItemChange;
                }
                return _ComingDataAgentVM;
            }
        }


        private UserControls.AgentViewModel _ExpireDataAgentVM;
        public UserControls.AgentViewModel ExpireDataAgentVM {
            get {
                if (_ExpireDataAgentVM == null) {
                    _ExpireDataAgentVM = new UserControls.AgentViewModel();
                    _ExpireDataAgentVM.AgentItemChange += AgentItemChange;
                }
                return _ExpireDataAgentVM;
            }
        }


        private UserControls.AgentViewModel _AppointmentExpireDataAgentVM;
        public UserControls.AgentViewModel AppointmentExpireDataAgentVM {
            get {
                if (_AppointmentExpireDataAgentVM == null) {
                    _AppointmentExpireDataAgentVM = new UserControls.AgentViewModel();
                    _AppointmentExpireDataAgentVM.AgentItemChange += AgentItemChange;
                }
                return _AppointmentExpireDataAgentVM;
            }
        }


        private UserControls.AgentViewModel _FollowDataAgentVM;
        public UserControls.AgentViewModel FollowDataAgentVM {
            get {
                if (_FollowDataAgentVM == null) {
                    _FollowDataAgentVM = new UserControls.AgentViewModel();
                    _FollowDataAgentVM.AgentItemChange += AgentItemChange;
                }
                return _FollowDataAgentVM;
            }
        }


        private UserControls.AgentViewModel _SolutionExpireDataAgentVM;
        public UserControls.AgentViewModel SolutionExpireDataAgentVM {
            get {
                if (_SolutionExpireDataAgentVM == null) {
                    _SolutionExpireDataAgentVM = new UserControls.AgentViewModel();
                    _SolutionExpireDataAgentVM.AgentItemChange += AgentItemChange;
                }
                return _SolutionExpireDataAgentVM;
            }
        }

        #endregion

        private List<Share.Models.Option> _LabelItemSource;
        public List<Share.Models.Option> LabelItemSource { get { return _LabelItemSource; } set { Set(() => LabelItemSource, ref _LabelItemSource, value); } }


        private GetCreditControlAgentListResult _AgentData;
        public GetCreditControlAgentListResult AgentData {
            get { return _AgentData; }
            set {
                Set(() => AgentData, ref _AgentData, value);
                RaisePropertyChanged("AgentDataForList");
            }
        }

        public ObservableCollection<GetCreditControlAgentListResult> AgentDataForList {
            get {
                ObservableCollection<GetCreditControlAgentListResult> _AgentDataForList = new ObservableCollection<GetCreditControlAgentListResult>();
                if (AgentData != null) {
                    _AgentDataForList = new ObservableCollection<GetCreditControlAgentListResult>();
                    _AgentDataForList.Insert(0, AgentData);
                }
                return _AgentDataForList;
            }
            set { }
        }

        private ObservableCollection<GetCreditControlAgentListResult> _AgentDataLst;
        public ObservableCollection<GetCreditControlAgentListResult> AgentDataLst { get { return _AgentDataLst; } set { Set(() => AgentDataLst, ref _AgentDataLst, value); } }

        private ObservableCollection<Base.BaseService.GetAgentTreeResult> _AgentTreeData;
        public ObservableCollection<Base.BaseService.GetAgentTreeResult> AgentTreeData { get { return _AgentTreeData; } set { Set(() => AgentTreeData, ref _AgentTreeData, value); } }


        private ObservableCollection<Base.BaseService.GetAgentRelation_DisplayResult> _RelateAgentData;
        public ObservableCollection<Base.BaseService.GetAgentRelation_DisplayResult> RelateAgentData { get { return _RelateAgentData; } set { Set(() => RelateAgentData, ref _RelateAgentData, value); } }

        private ObservableCollection<Base.BaseService.GetAgentRelation_DisplayResult> _RelateAgent_OtherData;
        public ObservableCollection<Base.BaseService.GetAgentRelation_DisplayResult> RelateAgent_OtherData { get { return _RelateAgent_OtherData; } set { Set(() => RelateAgent_OtherData, ref _RelateAgent_OtherData, value); } }

        //<!--聯絡人-->
        private ObservableCollection<GetCreditControlAgentContactPersonResult> _ContactPersonData;
        public ObservableCollection<GetCreditControlAgentContactPersonResult> ContactPersonData { get { return _ContactPersonData; } set { Set(() => ContactPersonData, ref _ContactPersonData, value); } }

        private GetCreditControlAgentContactPersonResult _ContactPersonData_Item;
        public GetCreditControlAgentContactPersonResult ContactPersonData_Item {
            get { return _ContactPersonData_Item; }
            set {
                Set(() => ContactPersonData_Item, ref _ContactPersonData_Item, value);

                if (value != null) {
                    UcPhotoVM.wRefRID = value.RowID;
                }
            }
        }

        private long? _ContactPersonData_Value;
        public long? ContactPersonData_Value {
            get { return _ContactPersonData_Value; }
            set {
                Set(() => ContactPersonData_Value, ref _ContactPersonData_Value, value);

                if (value != null) {
                    UcPhotoVM.wRefRID = value;
                }
            }
        }

        //<!--貸款-->
        private ObservableCollection<GetCreditControlAgentIOUOutstandingResult> _IOUOutstandingData;
        public ObservableCollection<GetCreditControlAgentIOUOutstandingResult> IOUOutstandingData { get { return _IOUOutstandingData; } set { Set(() => IOUOutstandingData, ref _IOUOutstandingData, value); } }

        //<!--資產-->
        private ObservableCollection<GetCreditControlAgentDocumentResult> _DocumentData;
        public ObservableCollection<GetCreditControlAgentDocumentResult> DocumentData { get { return _DocumentData; } set { Set(() => DocumentData, ref _DocumentData, value); } }

        //<!--聯絡記錄-->
        private ObservableCollection<GetCreditControlAgentContactHistoryResult> _ContactHistoryData;
        public ObservableCollection<GetCreditControlAgentContactHistoryResult> ContactHistoryData { get { return _ContactHistoryData; } set { Set(() => ContactHistoryData, ref _ContactHistoryData, value); } }

        //<!--評估及意見-->
        private ObservableCollection<GetCreditControlAssessResult> _AssessHistoryData;
        public ObservableCollection<GetCreditControlAssessResult> AssessHistoryData { get { return _AssessHistoryData; } set { Set(() => AssessHistoryData, ref _AssessHistoryData, value); } }

        //<!--還款記錄-->
        private ObservableCollection<GetCreditControlAgentIOUReturnResult> _AgentIOUReturnData;
        public ObservableCollection<GetCreditControlAgentIOUReturnResult> AgentIOUReturnData { get { return _AgentIOUReturnData; } set { Set(() => AgentIOUReturnData, ref _AgentIOUReturnData, value); } }

        // 直接授信
        private bool __IsTotal = false;
        public bool IsTotal {
            get { return __IsTotal; }
            set {
                Set(() => IsTotal, ref __IsTotal, value);
            }
        }

        private char __IsBadDebtOnly = 'N';
        public char IsBadDebtOnly {
            get { return __IsBadDebtOnly; }
            set {
                Set(() => IsBadDebtOnly, ref __IsBadDebtOnly, value);
            }
        }

        private char __IsShowSubsidiary = 'N';
        public char IsShowSubsidiary {
            get { return __IsShowSubsidiary; }
            set {
                Set(() => IsShowSubsidiary, ref __IsShowSubsidiary, value);
            }
        }


        #endregion

        #region Command

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }
        public override void Run_AddCommand() {

            //CreatePopup(typeof(CreditControlContactView).Module.Name,
            //    typeof(CreditControlContactView).FullName,
            //    "CREDIT_CONTROL_CONTACT_VIEW",
            //    new ModelBase() { bRowID = -1, bAgentCodeIn = AgentData == null ? "" : AgentData.wAgentCodeIn },
            //    true,
            //    ActionType.INSERT);

            base.Run_AddCommand();
        }
        public override void Run_Ext1Command() {
            if (AgentData != null) {
                CreatePopup(typeof(PopupUploadFileView), "", new UploadFileModel() {
                    wRefRID = AgentData.wAgentCodeIn,
                    wCategory = FileCategory.AGENT.ToString(),
                    wRefTable = "mAgent",
                    pShowType = (FileType.DOC | FileType.ASSET)
                },
                    true, ActionType.INSERT);
            }
            base.Run_Ext1Command();
        }

        private ICommand _BookMarkCommand;
        public ICommand BookMarkCommand {
            get {
                if (_BookMarkCommand == null) {
                    _BookMarkCommand = new RelayCommand(Set_BookMark);
                }
                return _BookMarkCommand;
            }
        }

        private ICommand _PopPageCommand;
        public ICommand PopPageCommand {
            get {
                if (_PopPageCommand == null) {
                    _PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param as string));
                }
                return _PopPageCommand;
            }
        }

        //Grid Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private ICommand _editAssessGrid;
        public ICommand editAssessGrid {
            get {
                if (_editAssessGrid == null) {
                    _editAssessGrid = new RelayCommand<object>((param) => EditAssessData(param));
                }
                return _editAssessGrid;
            }
        }

        private ICommand _editDocGrid;
        public ICommand editDocGrid {
            get {
                if (_editDocGrid == null) {
                    _editDocGrid = new RelayCommand<object>((param) => EditDocData(param));
                }
                return _editDocGrid;
            }
        }

        private ICommand _downloadDocGrid;
        public ICommand downloadDocGrid {
            get {
                if (_downloadDocGrid == null) {
                    _downloadDocGrid = new RelayCommand<object>((param) => DownloadDocFile(param));
                }
                return _downloadDocGrid;
            }
        }

        private ICommand __Set_AgentRelate;
        public ICommand Set_AgentRelate {
            get {
                if (__Set_AgentRelate == null) {
                    __Set_AgentRelate = new RelayCommand(() => Set_AgentRelation('N'));
                }
                return __Set_AgentRelate;
            }
        }


        private ICommand __Set_AgentRelate_Other;
        public ICommand Set_AgentRelate_Other {
            get {
                if (__Set_AgentRelate_Other == null) {
                    __Set_AgentRelate_Other = new RelayCommand(() => Set_AgentRelation('Y'));
                }
                return __Set_AgentRelate_Other;
            }
        }


        #endregion

        #region Event
        private void AgentItemChange(object sender, EventArgs e) {

            if (sender == null) {
                AgentData = null;
                AgentDataLst = null;
                AgentTreeData = null;
                RelateAgentData = null;
                RelateAgent_OtherData = null;
                ContactHistoryData = null;
                AssessHistoryData = null;
                ContactPersonData = null;
                IOUOutstandingData = null;
                DocumentData = null;
                AgentIOUReturnData = null;
                LabelItemSource = null;

                UcPhotoVM.wPhoto = null;
            } else {
                GetCreditControlAgentListResult _p = ((GetCreditControlAgentListResult)sender);

                //List<Task> _TasksLst = new List<Task>();

                //if (cts != null) {
                //    cts.Cancel();
                //}

                //cts = new CancellationTokenSource();
                //aa++;
                //_TasksLst.Add(new Task(() => Load_AgentData(_p.wAgentCodeIn), cts.Token));
                //_TasksLst.Add(new Task(() => Load_AgentTree(_p.wAgentCodeIn), cts.Token));
                //_TasksLst.Add(new Task(() => Load_ContactHistory(_p.wAgentCodeIn), cts.Token));
                //_TasksLst.Add(new Task(() => Load_ContactPerson(_p.wAgentCodeIn), cts.Token));
                //_TasksLst.Add(new Task(() => Load_Document(_p.wAgentCodeIn), cts.Token));
                //_TasksLst.Add(new Task(() => Load_IOUOutstanding(_p.wAgentCodeIn), cts.Token));
                //_TasksLst.Add(new Task(() => Load_AgentIOUReturn(_p.wAgentCodeIn), cts.Token));

                //foreach (var item in _TasksLst) {
                //    item.Start();

                //}

                //cts.Cancel();

                UcPhotoVM.wRefRID = Int64.Parse(_p.wAgentCodeIn);

                Load_AgentData(_p.wAgentCodeIn);
                Load_AgentTree(_p.wAgentCodeIn);
                Load_RelateAgentData(_p.wAgentCodeIn);
                Load_RelateAgent_OtherData(_p.wAgentCodeIn);
                Load_ContactHistory(_p.wAgentCodeIn);
                Load_Assess(_p.wAgentCodeIn);
                Load_AgentLabel(_p.wAgentCodeIn);
                Load_ContactPerson(_p.wAgentCodeIn);
                Load_Document(_p.wAgentCodeIn);
                Load_IOUOutstanding(_p.wAgentCodeIn);
                Load_AgentIOUReturn(_p.wAgentCodeIn);
                //UcPhotoVM.wRefRID = _p.wAgentCodeIn;                
            }

        }

        #endregion

        #region Function
        private async void LoadData() {
            IsBusy = true;
            try {
                IsTotal = !string.IsNullOrEmpty(_spvm.UcList1VM.SelectedItem.Key) && _spvm.UcList1VM.SelectedItem.Key.First() == 'D';
                IsBadDebtOnly = (_spvm.wCheckBox8 ?? "").FirstOrDefault() == 'Y' ? 'B' : (_spvm.wCheckBox6 ?? "").FirstOrDefault();
                IsShowSubsidiary = (_spvm.UcList1VM.SelectedItem.Key ?? "").FirstOrDefault();

                string _pLabel = string.Join(",", _spvm.UcList2VM.ItemList.Where(q => q.IsSelected == true).Select(s => s.Key.ToString()).ToArray());

                decimal _pOverdueOrderPc = 0, pOverdueAmtPc = 0;
                int pCreditExpDay = 0;
                decimal.TryParse(_spvm.wText1, out _pOverdueOrderPc);
                decimal.TryParse(_spvm.wText2, out pOverdueAmtPc);
                int.TryParse(_spvm.wText3, out pCreditExpDay);

                GetCreditControlAgentListRp _u = await _repository.GetCreditControlAgentListAsync(new GetCreditControlAgentListRt() {
                    pType = "ALL",
                    pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn,
                    pShowSubsidiary = (_spvm.UcList1VM.SelectedItem.Key ?? "").FirstOrDefault(),
                    pTeam = "",
                    pLabel = _pLabel,
                    pOnlyOverdue = (_spvm.wCheckBox1 ?? "").FirstOrDefault(),
                    pIsBookmark = (_spvm.wCheckBox2 ?? "").FirstOrDefault(),
                    pNotShowHoldComm = (_spvm.wCheckBox3 ?? "").FirstOrDefault(),

                    pFailFm = _spvm.UcIntRangeVM.wFmInt ?? -1,
                    pFailTo = _spvm.UcIntRangeVM.wToInt ?? -1,
                    pDisConnectFm = _spvm.UcIntRangeVM2.wFmInt ?? -1,
                    pDisConnectTo = _spvm.UcIntRangeVM2.wToInt ?? -1,
                    pAppointmentFm = _spvm.UcIntRangeVM3.wFmInt ?? -1,
                    pAppointmentTo = _spvm.UcIntRangeVM3.wToInt ?? -1,
                    pDayPassedFm = _spvm.UcIntRangeVM4.wFmInt ?? 0,
                    pDayPassedTo = _spvm.UcIntRangeVM4.wToInt ?? 0,
                    pNoReturnFm = _spvm.UcIntRangeVM5.wFmInt ?? 0,
                    pNoReturnTo = _spvm.UcIntRangeVM5.wToInt ?? 0,
                    pOutStandingPenaltyFm = _spvm.UcIntRangeVM7.wFmInt ?? 0,
                    pOutStandingPenaltyTo = _spvm.UcIntRangeVM7.wToInt ?? 0,
                    pOverdueFm = (_spvm.UcIntRangeVM6.wFmInt ?? 0) * 10000,
                    pOverdueTo = (_spvm.UcIntRangeVM6.wToInt ?? 0) * 10000,
                    pOverdueOrderPc = _pOverdueOrderPc,
                    pOverdueAmtPc = pOverdueAmtPc,
                    pCreditExpDay = pCreditExpDay,

                    pAppointmentDateFm = _spvm.UcDateTimePeriodVM.wFmDate,
                    pAppointmentDateTo = _spvm.UcDateTimePeriodVM.wToDate,
                    pFollowDateFm = _spvm.UcDateTimePeriod2VM.wFmDate,
                    pFollowDateTo = _spvm.UcDateTimePeriod2VM.wToDate,
                    pSolutionExpDateFm = _spvm.UcDateTimePeriod3VM.wFmDate,
                    pSolutionExpDateTo = _spvm.UcDateTimePeriod3VM.wToDate,

                    pBadDebtOnly = (_spvm.wCheckBox6 ?? "").FirstOrDefault(),
                    pFreezeOnly = (_spvm.wCheckBox7 ?? "").FirstOrDefault(),
                    pShowALL = (_spvm.wCheckBox8 ?? "").FirstOrDefault(),
                    pCheckPlan = (!string.IsNullOrEmpty(_spvm.wCheckBox4) && !string.IsNullOrEmpty(_spvm.wCheckBox5)) ? ((_spvm.wCheckBox4.First() == 'Y' && _spvm.wCheckBox5.First() == 'N') ? 'Y' : (_spvm.wCheckBox4.First() == 'N' && _spvm.wCheckBox5.First() == 'Y') ? 'N' : 'A') : 'A',
                    pAppointmentStatus = _spvm.UcList3VM.SelectedItem.Key,
                    pLineGrp = LoginInfo.wLineGrp
                });

                if (_u.wRecordCount > 0) {
                    Set_AgentList(CCTabType.ALL, new ObservableCollection<GetCreditControlAgentListResult>(_u.wLst.OrderBy(o => o.wStatus).ThenBy(o => o.wLineGrp).ThenBy(o => o.wAgentCode)));
                    //Set_AgentList(CCTabType.NEWCASE, AllDataAgentVM.AgentListFull);
                    //Set_AgentList(CCTabType.FOLLOWCASE, AllDataAgentVM.AgentListFull);
                    //Set_AgentList(CCTabType.BOOKMARK, AllDataAgentVM.AgentListFull);
                    //Set_AgentList(CCTabType.BLACKLIST, AllDataAgentVM.AgentListFull);
                    Set_AgentList(CCTabType.COMING, AllDataAgentVM.AgentListFull);
                    Set_AgentList(CCTabType.EXPIRE, AllDataAgentVM.AgentListFull);
                    Set_AgentList(CCTabType.APPOINTMENT, AllDataAgentVM.AgentListFull);
                    Set_AgentList(CCTabType.FOLLOW, AllDataAgentVM.AgentListFull);
                    Set_AgentList(CCTabType.SOLUTIONEXP, AllDataAgentVM.AgentListFull);
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    AllDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>();
                    //NewCaseDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>();
                    //FollowCaseDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>();
                    //BookMarkDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>();
                    //ComingDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>();
                    ComingDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>();
                    ExpireDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>();
                    AppointmentExpireDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>();
                    FollowDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>();
                    SolutionExpireDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>();

                    AllDataAgentVM.IsTotal = IsTotal;
                    //NewCaseDataAgentVM.IsTotal = IsTotal;
                    //FollowCaseDataAgentVM.IsTotal = IsTotal;
                    //BookMarkDataAgentVM.IsTotal = IsTotal;
                    //ComingDataAgentVM.IsTotal = IsTotal;

                    ComingDataAgentVM.IsTotal = IsTotal;
                    ExpireDataAgentVM.IsTotal = IsTotal;
                    AppointmentExpireDataAgentVM.IsTotal = IsTotal;
                    FollowDataAgentVM.IsTotal = IsTotal;
                    SolutionExpireDataAgentVM.IsTotal = IsTotal;

                    AllTabHeader = "0";
                    //NewCaseTabHeader = "0";
                    //FollowCaseTabHeader = "0";
                    //BookMarkTabHeader = "0";
                    //ComingTabHeader = "0";
                    ComingTabHeader = "0";
                    ExpireTabHeader = "0";
                    AppointmentExpireTabHeader = "0";
                    FollowTabHeader = "0";
                    SolutionExpireTabHeader = "0";

                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void Set_AgentList(CCTabType pTabType, ObservableCollection<GetCreditControlAgentListResult> pData) {
            Char _subsidiaryMode = (_spvm.UcList1VM.SelectedItem.Key ?? "").FirstOrDefault();

            switch (pTabType) {
                case CCTabType.ALL:
                    AllDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>(pData);
                    AllDataAgentVM.IsTotal = IsTotal;
                    AllDataAgentVM.IsBadDebtOnly = IsBadDebtOnly;
                    AllDataAgentVM.SubsidiaryMode = _subsidiaryMode;
                    AllTabHeader = pData.Count.ToString();
                    break;
                //case CCTabType.NEWCASE:
                //    NewCaseDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>(pData.Where(q => q.wIsNew == "Y"));
                //    NewCaseDataAgentVM.IsTotal = IsTotal;
                //    NewCaseTabHeader = pData.Where(q => q.wIsNew == "Y").Count().ToString();
                //    break;
                //case CCTabType.FOLLOWCASE:
                //    FollowCaseDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>(pData.Where(q => q.wIsFollow == "Y"));
                //    FollowCaseDataAgentVM.IsTotal = IsTotal;
                //    FollowCaseTabHeader = pData.Where(q => q.wIsFollow == "Y").Count().ToString();
                //    break;
                //case CCTabType.BOOKMARK:
                //    BookMarkDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>(pData.Where(q => q.wIsBookmark == "Y"));
                //    BookMarkDataAgentVM.IsTotal = IsTotal;
                //    BookMarkTabHeader = pData.Where(q => q.wIsBookmark == "Y").Count().ToString();
                //    break;
                //case CCTabType.BLACKLIST:
                //    BlackListDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>(pData.Where(q => q.wIsBlackList == 'Y'));
                //    BlackListDataAgentVM.IsTotal = IsTotal;
                //    BlackListTabHeader = pData.Where(q => q.wIsBlackList == 'Y').Count().ToString();
                //    break;

                case CCTabType.COMING:
                    ComingDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>(pData.Where(q => q.wIsComing == "Y"));
                    ComingDataAgentVM.IsTotal = IsTotal;
                    ComingDataAgentVM.IsBadDebtOnly = IsBadDebtOnly;
                    ComingDataAgentVM.SubsidiaryMode = _subsidiaryMode;
                    ComingTabHeader = pData.Where(q => q.wIsComing == "Y").Count().ToString();
                    break;
                case CCTabType.EXPIRE:
                    ExpireDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>(pData.Where(q => q.wIsExprie == "Y"));
                    ExpireDataAgentVM.IsTotal = IsTotal;
                    ExpireDataAgentVM.IsBadDebtOnly = IsBadDebtOnly;
                    ExpireDataAgentVM.SubsidiaryMode = _subsidiaryMode;
                    ExpireTabHeader = pData.Where(q => q.wIsExprie == "Y").Count().ToString();
                    break;
                case CCTabType.APPOINTMENT:
                    AppointmentExpireDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>(pData.Where(q => q.wIsAppointmentExpire == "Y"));
                    AppointmentExpireDataAgentVM.IsTotal = IsTotal;
                    AppointmentExpireDataAgentVM.IsBadDebtOnly = IsBadDebtOnly;
                    AppointmentExpireDataAgentVM.SubsidiaryMode = _subsidiaryMode;
                    AppointmentExpireTabHeader = pData.Where(q => q.wIsAppointmentExpire == "Y").Count().ToString();
                    break;
                case CCTabType.FOLLOW:
                    FollowDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>(pData.Where(q => q.wIsFollow == "Y"));
                    FollowDataAgentVM.IsTotal = IsTotal;
                    FollowDataAgentVM.IsBadDebtOnly = IsBadDebtOnly;
                    FollowDataAgentVM.SubsidiaryMode = _subsidiaryMode;
                    FollowTabHeader = pData.Where(q => q.wIsFollow == "Y").Count().ToString();
                    break;
                case CCTabType.SOLUTIONEXP:
                    SolutionExpireDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListResult>(pData.Where(q => q.wIsSolutionExpire == "Y"));
                    SolutionExpireDataAgentVM.IsTotal = IsTotal;
                    SolutionExpireDataAgentVM.IsBadDebtOnly = IsBadDebtOnly;
                    SolutionExpireDataAgentVM.SubsidiaryMode = _subsidiaryMode;
                    SolutionExpireTabHeader = pData.Where(q => q.wIsSolutionExpire == "Y").Count().ToString();
                    break;
            }

        }

        private void EditData(object pRecord) {

            CreatePopup(typeof(CreditControlContactView).Module.Name,
                typeof(CreditControlContactView).FullName,
                "CREDIT_CONTROL_CONTACT_VIEW",
                new ModelBase() { bRowID = ((GetCreditControlAgentContactHistoryResult)pRecord).RowID, bAgentCodeIn = AgentData == null ? "" : AgentData.wAgentCodeIn },
                true,
                ActionType.EDIT);

        }

        private void EditAssessData(object pRecord) {

            CreatePopup(typeof(CreditControlAssessView).Module.Name,
                typeof(CreditControlAssessView).FullName,
                "CREDIT_CONTROL_ASSESS_VIEW",
                new ModelBase() { bRowID = ((GetCreditControlAssessResult)pRecord).RowID, bAgentCodeIn = AgentData == null ? "" : AgentData.wAgentCodeIn },
                true,
                ActionType.EDIT);

        }

        private void EditDocData(object pRecord) {
            GetCreditControlAgentDocumentResult selectedItem = (GetCreditControlAgentDocumentResult)pRecord;
            CreatePopup(typeof(PopupUploadFileView).Module.Name, typeof(PopupUploadFileView).FullName, "CCAsset_PopupUploadFileView", new UploadFileModel() {
                wRefRID = AgentData.wAgentCodeIn,
                wDesc = selectedItem.wDesc,
                wFile = selectedItem.wDocName + "." + selectedItem.wDocExt,
                RowID = selectedItem.RowID,
                wStatus = selectedItem.wStatus,
                wCategory = FileCategory.AGENT.ToString(),
                wType = selectedItem.wType,
                pShowType = (FileType.DOC | FileType.ASSET),
                wFileName = selectedItem.wDocName,
                wFileExt = selectedItem.wDocExt,
                wByteFile = selectedItem.wFileData.Bytes,
                wRefTable = "mAgent"
            }, true, ActionType.EDIT);

        }

        private void DownloadDocFile(object pRecord) {
            GetCreditControlAgentDocumentResult selectedItem = (GetCreditControlAgentDocumentResult)pRecord;
            byte[] _byteFile = Download(selectedItem.wRefRID.ToString(), (long)selectedItem.RowID);

            Stream stream = new MemoryStream(_byteFile);

            SaveFileDialog file = new SaveFileDialog();
            file.ShowDialog();

            if (file.FileName != "") {
                File.WriteAllBytes(file.FileName + "." + selectedItem.wDocExt, _byteFile);
            }
        }

        private void Refresh_Agent(string pAgentCodeIn) {

            GetCreditControlAgentListRp _u = _repository.GetCreditControlAgentList(new GetCreditControlAgentListRt() {
                pType = "ALL",
                pAgentCodeIn = pAgentCodeIn,
                pShowSubsidiary = IsShowSubsidiary,
                pTeam = "",
                pLabel = "",
                pOnlyOverdue = 'N',
                pIsBookmark = 'N',
                pNotShowHoldComm = 'N',
                pFailFm = -1,
                pFailTo = -1,
                pDisConnectFm = -1,
                pDisConnectTo = -1,
                pAppointmentFm = -1,
                pAppointmentTo = -1,
                pDayPassedFm = 0,
                pDayPassedTo = 0,
                pNoReturnFm = 0,
                pNoReturnTo = 0,
                pOutStandingPenaltyFm = 0,
                pOutStandingPenaltyTo = 0,
                pOverdueFm = 0,
                pOverdueTo = 0,
                pOverdueOrderPc = 0,
                pOverdueAmtPc = 0,
                pCreditExpDay = 0,
                pAppointmentDateFm = null,
                pAppointmentDateTo = null,
                pFollowDateFm = null,
                pFollowDateTo = null,
                pSolutionExpDateFm = null,
                pSolutionExpDateTo = null,
                pBadDebtOnly = 'N',
                pFreezeOnly = 'N',
                pShowALL = 'Y',
                pCheckPlan = 'A',
                pAppointmentStatus = "",
                pLineGrp = LoginInfo.wLineGrp//2017-05-18 R#30577 加上wLineGrp處理
            });

            if (_u.wRecordCount > 0) {

                //Check BlackList                
                GetCreditControlAgentListResult _record = AllDataAgentVM.AgentListFull.Where(q => q.wAgentCodeIn == pAgentCodeIn).FirstOrDefault();


                _record.wIsBlackList = _u.wLst.FirstOrDefault().wIsBlackList;
                //_record.wIsNew = _u.wLst.FirstOrDefault().wIsNew;
                _record.wIsBookmark = _u.wLst.FirstOrDefault().wIsBookmark;

                _record.wIsComing = _u.wLst.FirstOrDefault().wIsComing;
                _record.wIsExprie = _u.wLst.FirstOrDefault().wIsExprie;
                _record.wIsAppointmentExpire = _u.wLst.FirstOrDefault().wIsAppointmentExpire;
                _record.wIsFollow = _u.wLst.FirstOrDefault().wIsFollow;
                _record.wIsSolutionExpire = _u.wLst.FirstOrDefault().wIsSolutionExpire;

                _record.wStatus = _u.wLst.FirstOrDefault().wStatus;
                _record.wLatestContactDT = _u.wLst.FirstOrDefault().wLatestContactDT;
                _record.wFirstFollowDt = _u.wLst.FirstOrDefault().wFirstFollowDt;

                //Set_AgentList(CCTabType.BLACKLIST, AllDataAgentVM.AgentListFull);
                //Set_AgentList(CCTabType.FOLLOWCASE, AllDataAgentVM.AgentListFull);
                //Set_AgentList(CCTabType.NEWCASE, AllDataAgentVM.AgentListFull);
                //Set_AgentList(CCTabType.BOOKMARK, AllDataAgentVM.AgentListFull);

                Set_AgentList(CCTabType.ALL, AllDataAgentVM.AgentListFull);
                Set_AgentList(CCTabType.COMING, AllDataAgentVM.AgentListFull);
                Set_AgentList(CCTabType.EXPIRE, AllDataAgentVM.AgentListFull);
                Set_AgentList(CCTabType.APPOINTMENT, AllDataAgentVM.AgentListFull);
                Set_AgentList(CCTabType.FOLLOW, AllDataAgentVM.AgentListFull);
                Set_AgentList(CCTabType.SOLUTIONEXP, AllDataAgentVM.AgentListFull);

                if (AgentData != null) {
                    AgentDataLst = new ObservableCollection<GetCreditControlAgentListResult>(_u.wLst);
                    AgentData = _u.wLst.FirstOrDefault();

                    Load_ContactHistory(pAgentCodeIn);
                    Load_Assess(pAgentCodeIn);
                    Load_AgentLabel(pAgentCodeIn);
                    Load_ContactPerson(pAgentCodeIn);
                    Load_Document(pAgentCodeIn);
                    Load_IOUOutstanding(pAgentCodeIn);
                    Load_AgentIOUReturn(pAgentCodeIn);
                }

            } else {
                AgentData = null;
            }
        }

        private async void Load_AgentData(string pAgentCodeIn) {
            AgentData = null;
            IsBusy = true;
            try {
                GetCreditControlAgentListRp _u = await _repository.GetCreditControlAgentListAsync(new GetCreditControlAgentListRt() {
                    pType = "ALL",
                    pAgentCodeIn = pAgentCodeIn,
                    pShowSubsidiary = IsShowSubsidiary,
                    pTeam = "",
                    pLabel = "",
                    pOnlyOverdue = 'N',
                    pIsBookmark = 'N',
                    pNotShowHoldComm = 'N',
                    pFailFm = -1,
                    pFailTo = -1,
                    pDisConnectFm = -1,
                    pDisConnectTo = -1,
                    pAppointmentFm = -1,
                    pAppointmentTo = -1,
                    pDayPassedFm = 0,
                    pDayPassedTo = 0,
                    pNoReturnFm = 0,
                    pNoReturnTo = 0,
                    pOutStandingPenaltyFm = 0,
                    pOutStandingPenaltyTo = 0,
                    pOverdueFm = 0,
                    pOverdueTo = 0,
                    pOverdueOrderPc = 0,
                    pOverdueAmtPc = 0,
                    pCreditExpDay = 0,
                    pAppointmentDateFm = null,
                    pAppointmentDateTo = null,
                    pFollowDateFm = null,
                    pFollowDateTo = null,
                    pSolutionExpDateFm = null,
                    pSolutionExpDateTo = null,
                    pBadDebtOnly = 'N',
                    pFreezeOnly = 'N',
                    pShowALL = 'Y',
                    pCheckPlan = 'A',
                    pAppointmentStatus = "",
                    pLineGrp = LoginInfo.wLineGrp//2017-05-18 R#30577 加上wLineGrp處理
                });

                if (_u.wRecordCount > 0) {
                    AgentDataLst = new ObservableCollection<GetCreditControlAgentListResult>(_u.wLst);
                    var _q = _u.wLst.Where(q => q.wAgentCodeIn == pAgentCodeIn);
                    if (_q.Any())
                        AgentData = _q.FirstOrDefault();
                    else
                        AgentData = _u.wLst.FirstOrDefault();
                } else {
                    AgentData = null;
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void Load_AgentTree(string pAgentCodeIn) {
            Base.BaseService.GetAgentTreeRp _u = await GetAgentTree(pAgentCodeIn, 'Y');

            if (_u.wRecordCount > 0) {
                AgentTreeData = new ObservableCollection<Base.BaseService.GetAgentTreeResult>(_u.wLst);
            } else {
                AgentTreeData = null;
            }
        }

        private void Set_AgentRelation(Char pOtherAgent) {
            if (AgentData != null) {
                if (CreatePopup(typeof(PopupAgentRelateView).Module.Name,
                    typeof(PopupAgentRelateView).FullName,
                    "CREDIT_CONTROL_AGENTRELATE",
                    new ModelBase() { bAgentCodeIn = AgentData.wAgentCodeIn, bRt = new Base.BaseService.GetAgentRelationRt() { pAgentCodeIn = AgentData.wAgentCodeIn, pOtherAgent = pOtherAgent } },
                    false,
                    ActionType.EDIT)) {
                    if (pOtherAgent == 'N') {
                        Load_RelateAgentData(AgentData.wAgentCodeIn);
                    } else {
                        Load_RelateAgent_OtherData(AgentData.wAgentCodeIn);
                    }

                }
            }
        }

        private async void Load_RelateAgentData(string pAgentCodeIn) {

            Base.BaseService.GetAgentRelation_DisplayRp _u = await GetAgentRelation_Display(pAgentCodeIn, 'N');

            if (_u.wRecordCount > 0) {
                RelateAgentData = new ObservableCollection<Base.BaseService.GetAgentRelation_DisplayResult>(_u.wLst);
            } else {
                RelateAgentData = null;
            }
        }

        private async void Load_RelateAgent_OtherData(string pAgentCodeIn) {

            Base.BaseService.GetAgentRelation_DisplayRp _u = await GetAgentRelation_Display(pAgentCodeIn, 'Y');

            if (_u.wRecordCount > 0) {
                RelateAgent_OtherData = new ObservableCollection<Base.BaseService.GetAgentRelation_DisplayResult>(_u.wLst);
            } else {
                RelateAgent_OtherData = null;
            }
        }

        private async void Load_AgentLabel(string pAgentCodeIn) {
            LabelItemSource = await GetAgentLabel_CreditControl(pAgentCodeIn);
        }

        private async void Load_ContactHistory(string pAgentCodeIn) {

            GetCreditControlAgentContactHistoryRp _u = await _repository.GetCreditControlAgentContactHistoryAsync(new GetCreditControlAgentContactHistoryRt() { pAgentCodeIn = pAgentCodeIn, pIsEnded = "", bPageNum = 1, bPageSize = 2 });

            if (_u.wRecordCount > 0) {
                ContactHistoryData = new ObservableCollection<GetCreditControlAgentContactHistoryResult>(_u.wLst);
                //if (ContactHistoryData.FirstOrDefault().wLabel != null) {

                //    //List<Share.Models.Option> _tmpLabelList = new List<Share.Models.Option>(Func.Get_ValueSource("CCCONTACTLABEL", false, 'N'));

                //    //foreach (string LabelKey in ContactHistoryData.FirstOrDefault().wLabel.Split(',')) {
                //    //    if (_tmpLabelList.Where(q => q.Key == LabelKey).Any()) {
                //    //        _tmpLabelList.Where(q => q.Key == LabelKey).FirstOrDefault().IsSelected = true;
                //    //    }
                //    //}
                //    //List<Share.Models.Option> _tmpLabelListResult = new List<Share.Models.Option>();
                //    //_tmpLabelListResult.AddRange(_tmpLabelList.Where(q => q.IsSelected == true));
                //    LabelItemSource = await GetAgentLabel(pAgentCodeIn);

                //} else {
                //    LabelItemSource = null;
                //}

            } else {
                ContactHistoryData = null;
                LabelItemSource = null;
            }
        }

        private async void Load_Assess(string pAgentCodeIn) {

            GetCreditControlAssessRp _u = await _repository.GetCreditControlAssessAsync(new GetCreditControlAssessRt() { pAgentCodeIn = pAgentCodeIn, pDept = "", bPageNum = 1, bPageSize = 2 });

            if (_u.wRecordCount > 0) {
                AssessHistoryData = new ObservableCollection<GetCreditControlAssessResult>(_u.wLst);
            } else {
                AssessHistoryData = null;
            }
        }

        private async void Load_ContactPerson(string pAgentCodeIn, bool IsPopup = false) {
            if (IsPopup) {
                GetCreditControlAgentContactPersonRp _u = await _repository.GetCreditControlAgentContactPersonAsync(new GetCreditControlAgentContactPersonRt() { pAgentCodeIn = pAgentCodeIn, bPageNum = 1, bPageSize = 99999 });

                var _GridView = new GridView();

                _GridView.Columns.Add(new GridViewColumn() { Header = Lang.wCName, DisplayMemberBinding = new Binding("wCName") });
                _GridView.Columns.Add(new GridViewColumn() { Header = Lang.wCName, DisplayMemberBinding = new Binding("wAuthIdentity") { Converter = new Share.Helper.Converters.StatusToStrConverter(), ConverterParameter = Share.Global.OptionLst.AuthIdentityLst.Options } });
                _GridView.Columns.Add(new GridViewColumn() { Header = Lang.global_txtPreferLang, DisplayMemberBinding = new Binding("wLang1") });
                _GridView.Columns.Add(new GridViewColumn() { Header = Lang.wTel, DisplayMemberBinding = new Binding("wTel") });

                CreatePopup_List(new PopupListModel() { pView = _GridView, pDataSet = new List<object>(_u.wLst), pTitle = Lang.txtContactPerson });

            } else {
                GetCreditControlAgentContactPersonRp _u = await _repository.GetCreditControlAgentContactPersonAsync(new GetCreditControlAgentContactPersonRt() { pAgentCodeIn = pAgentCodeIn, bPageNum = 1, bPageSize = 5 });

                if (_u.wRecordCount > 0) {
                    ContactPersonData = new ObservableCollection<GetCreditControlAgentContactPersonResult>(_u.wLst);
                } else {
                    ContactPersonData = null;
                }
            }
        }

        private async void Load_Document(string pAgentCodeIn) {
            GetCreditControlAgentDocumentRp _u = await _repository.GetCreditControlAgentDocumentAsync(new GetCreditControlAgentDocumentRt() { pAgentCodeIn = pAgentCodeIn, bPageNum = 1, bPageSize = 1 });

            if (_u.wRecordCount > 0) {
                DocumentData = new ObservableCollection<GetCreditControlAgentDocumentResult>(_u.wLst);
            } else {
                DocumentData = null;
            }
        }

        private async void Load_IOUOutstanding(string pAgentCodeIn) {
            GetCreditControlAgentIOUOutstandingRp _u = await _repository.GetCreditControlAgentIOUOutstandingAsync(new GetCreditControlAgentIOUOutstandingRt() { pAgentCodeIn = pAgentCodeIn, pIncludeSubsidiary = 'N', pOverdueOnly = 'N', pPenaltyOnly = 'N', bPageNum = 1, pBadDebtOnly = IsBadDebtOnly, bPageSize = 2 });

            if (_u.wRecordCount > 0) {
                IOUOutstandingData = new ObservableCollection<GetCreditControlAgentIOUOutstandingResult>(_u.wLst);
            } else {
                IOUOutstandingData = null;
            }
        }

        private async void Load_AgentIOUReturn(string pAgentCodeIn) {
            GetCreditControlAgentIOUReturnRp _u = await _repository.GetCreditControlAgentIOUReturnAsync(new GetCreditControlAgentIOUOutstandingRt() { pAgentCodeIn = pAgentCodeIn, pIncludeSubsidiary = 'N', bPageNum = 1, bPageSize = 2 });

            if (_u.wRecordCount > 0) {
                AgentIOUReturnData = new ObservableCollection<GetCreditControlAgentIOUReturnResult>(_u.wLst);
            } else {
                AgentIOUReturnData = null;
            }
        }

        private void Set_BookMark() {
            if (AgentData != null && AgentData.wIsBlackList == 'N') {
                Check_ActionCodeProcess("BOOKMARK", null);
            }
        }

        private async void Set_BookMark(SetCreditControlBookmarkRt pRt) {

            SetCreditControlBookmarkRp _u = await _repository.SetCreditControlBookmarkAsync(pRt);
            if (_u.ErrCode == 0) {

                Refresh_Agent(pRt.pGetCreditControlBookmarkResult.FirstOrDefault().wAgentCodeIn);

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + " " + _u.msg);
            }

        }

        private void Pop_Page(string pPage) {
            switch (pPage) {
                case "IOUOutstanding":
                    if (AgentData != null) {
                        CreatePopup(typeof(CCAgentIOUOsView), "CCLst_IOUOutstanding", new AgentCreditControlModel() { bAgentCodeIn = AgentData.wAgentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N', pOverdueOnly = 'N', pPenaltyOnly = 'N', pBadDebtOnly = IsBadDebtOnly }, true);
                    }
                    break;
                case "ContactHistory":
                    if (AgentData != null) {
                        CreatePopup(typeof(CCAgentContactHistoryView), "CCLst_ContactHistory", new AgentCreditControlModel() { bAgentCodeIn = AgentData.wAgentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N' }, true);
                    }
                    break;
                case "AssessHistory":
                    if (AgentData != null) {
                        CreatePopup(typeof(CCAgentAssessHistoryView), "CCLst_AssessHistory", new AgentCreditControlModel() { bAgentCodeIn = AgentData.wAgentCodeIn }, true);
                    }
                    break;
                case "CreditHistory":
                    if (AgentData != null) {
                        CreatePopup(typeof(CCAgentCreditView), "CCLst_CreditHistory", new Model.AgentCreditControlModel() { bAgentCodeIn = AgentData.wAgentCodeIn, wStatus = 'C' }, true);
                    }
                    break;
                case "AgentSummary":
                    if (AgentData != null) {
                        CreatePopup_AgentSummary(AgentData.wAgentCodeIn);
                    }
                    break;
                case "AgentIOUReturn":
                    if (AgentData != null) {
                        CreatePopup(typeof(CCAgentIOUReturnView), "CCLst_AgentIOUReturn", new AgentCreditControlModel() { bAgentCodeIn = AgentData.wAgentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N' }, true);
                    }
                    break;
                case "Credit":
                    if (AgentData != null) {
                        CreatePopup(typeof(CCAgentCreditView), "CCLst_Credit", new Model.AgentCreditControlModel() { bAgentCodeIn = AgentData.wAgentCodeIn, wStatus = 'O' }, true);
                    }
                    break;
                case "ContactPerson":
                    if (AgentData != null) {
                        Load_ContactPerson(AgentData.wAgentCodeIn, true);
                    }
                    break;
                case "AssetsRecord":
                    if (AgentData != null) {
                        CreatePopup(typeof(CCAgentAssetsRecordView), "CCLst_AssetsRecord", new AgentCreditControlModel() { bAgentCodeIn = AgentData.wAgentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N' }, true);
                    }

                    break;
                case "Freeze":
                    CreatePopup(typeof(CCAgentFreezeView), "CCLst_Freeze", new AgentCreditControlModel() { bAgentCodeIn = AgentData.wAgentCodeIn, pIncludeSubsidiary = 'N', pIsFreezed = 'N' }, true);
                    break;
                case "FreezeLine":
                    CreatePopup(typeof(CCAgentFreezeView), "CCLst_Freeze", new AgentCreditControlModel() { bAgentCodeIn = AgentData.wAgentCodeIn, pIncludeSubsidiary = 'Y', pIsFreezed = 'N' }, true);
                    break;
                case "CCContact":
                    Check_ActionCodeProcess("INSERT", new ModelBase() { bRowID = -1, bAgentCodeIn = AgentData == null ? "" : AgentData.wAgentCodeIn }, "CREDITCONTROLLST_CONTACT");
                    break;
                case "CCAssess":
                    Check_ActionCodeProcess("INSERT", new ModelBase() { bRowID = -1, bAgentCodeIn = AgentData == null ? "" : AgentData.wAgentCodeIn }, "CREDITCONTROLLST_ASSESS");
                    break;
                case "Own_Photo":
                    if (AgentData != null) {
                        UcPhotoVM.wRefRID = Int64.Parse(AgentData.wAgentCodeIn);
                    }
                    break;

            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {


            switch (pFunctionCd) {
                case ViewModelCode.CREDITCONTROLLST:

                    switch (pActionType) {
                        #region BOOKMARK
                        case "BOOKMARK":
                            if (AgentData.wBookmarkTeam == null) {
                                //Create Bookmark
                                Set_BookMark(new SetCreditControlBookmarkRt() {
                                    bActionType = 'I',
                                    bMainCompNo = LoginInfo.wCompMainNo,
                                    pGetCreditControlBookmarkResult = new List<GetCreditControlBookmarkResult>() {
                        new GetCreditControlBookmarkResult() {
                            wCompNo = LoginInfo.wCompNo,
                            wCurDateTime = DateTime.UtcNow.AddHours(8),
                            wCageCodeIn = LoginInfo.wCageCodeIn,
                            wType = "AGENT",
                            wAgentCodeIn = AgentData.wAgentCodeIn,
                            wBookmarkStaff = UpdateUserRid ?? 0,
                            wBookmarkTeam = 'A',
                            wActive = 'A',
                            wUpdBy = UpdateUserRid ?? 0,
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wDate = DateTime.UtcNow.AddHours(8),
                            wShift =(LoginInfo.wInputShift??"").FirstOrDefault()
                        }
                    }.ToArray()
                                });

                            } else {
                                //Del Bookmark
                                GetCreditControlBookmarkRp _u = _repository.GetCreditControlBookmark(new GetCreditControlBookmarkRt() { pAgentCodeIn = AgentData.wAgentCodeIn, pType = "AGENT", pBookmarkTeam = 'A' });
                                if (_u.wRecordCount > 0) {

                                    _u.wLst.FirstOrDefault().wActive = 'T';

                                    Set_BookMark(new SetCreditControlBookmarkRt() {
                                        bActionType = 'U',
                                        bMainCompNo = LoginInfo.wCompMainNo,
                                        pGetCreditControlBookmarkResult = _u.wLst.ToArray()
                                    });

                                } else {
                                    // Case when other ppl update at the same time.
                                    ShowMessage(DialogType.Error, Lang.global_msgFail);
                                    Load_AgentData(AgentData.wAgentCodeIn);
                                }

                            }
                            break;
                            #endregion
                    }

                    break;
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
                case "CREDITCONTROLLST_ASSESS":
                    if (pActionType == "INSERT") {
                        CreatePopup(typeof(CreditControlAssessView).Module.Name,
                            typeof(CreditControlAssessView).FullName,
                            "CREDIT_CONTROL_ASSESS_VIEW",
                            pParam,
                            true,
                            ActionType.INSERT);
                    }

                    break;
            }


            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            switch (pFunctionCd) {
                case ViewModelCode.CREDITCONTROL_CONTACT:
                case ViewModelCode.CREDITCONTROL_ASSESS:
                    if (pRtnType == PopupResultType.Success) {
                        //介面有RECORD
                        if (AgentData != null) {
                            //相同AGENT
                            if (AgentData.wAgentCodeIn == ((ModelBase)pRtn).bAgentCodeIn) {
                                Refresh_Agent(((ModelBase)pRtn).bAgentCodeIn);
                            }
                        }
                    }
                    break;
                case "POPUPUPLOADFILE":
                    if (pRtnType == PopupResultType.Success) {
                        Load_Document(AgentData.wAgentCodeIn);
                        Load_AgentLabel(AgentData.wAgentCodeIn);
                    }
                    break;
                case ViewModelCode.CREDITCONTROL_DOC:
                    Load_Document(AgentData.wAgentCodeIn);
                    Load_AgentLabel(AgentData.wAgentCodeIn);
                    break;


            }



            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        #endregion





    }



}
