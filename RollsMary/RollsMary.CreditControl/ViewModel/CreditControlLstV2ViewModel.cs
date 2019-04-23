using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.View.Popup;
using RollsMary.Base.ViewModel;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Model;
using RollsMary.CreditControl.View;
using RollsMary.CreditControl.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;



namespace RollsMary.CreditControl.ViewModel {
    public class CreditControlLstV2ViewModel : RollsMary.Base.ViewModel.ViewModelBase {


        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            __ComingDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>();
            __ExpireDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>();
            __FollowDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>();
            __AppointmentExpireDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>();
            __SolutionExpireDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>();

            __AllDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>();
            __spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CreditControlLstV2ViewModel>(TypeKey);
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


        private Service.ICreditControlRepository __repository;
        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();
        private List<GetTeamMemberList_CreditControlResult> __AllTeamMemberList = new List<GetTeamMemberList_CreditControlResult>();
        //private string __curSelectedType = "";

        public RelayCommand AgentListHidenCommand { get; private set; }

        public CreditControlLstV2ViewModel(Service.ICreditControlRepository pRepository) {
            __repository = pRepository;
            AgentListHidenCommand = new RelayCommand(OnAgentListHidenCommand);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROLLSTV2;
            ModuleTitle = Lang.typeCREDITCONTROLLST_Core;

            Ext1ActionType = "UPLOAD";
            LabelExt1 = "UPLOAD";
            var uriSource = new Uri(@"/RollsMary.Share;Component/Resources/images/icoUpload.png", UriKind.Relative);
            ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSource);

            base.TitleName = Lang.typeCREDITCONTROLLST_Core;


            base.Set_ViewModel();
        }


        public override void Preload() {

            HideColumns = "3,4,5,6,7";
            GetCurrListByDateRp _curList = __repository.GetCurrListByDate();


            CNYToHKDData = _curList.wLst.Where(q => q.wCurr == "CNY" && q.wToCurr == "HKD").FirstOrDefault();
            HKDToCNYData = _curList.wLst.Where(q => q.wCurr == "HKD" && q.wToCurr == "CNY").FirstOrDefault();
            CreditControlLst = HorizontalDatalLst;

            GetCreditControlMarkerSumRp _CreditControlMarkerSum = __repository.GetCreditControlMarkerSum();
            CreditMarkerSumIOUData = new MarkerSum {
                wCredit =
                                                      ((_CreditControlMarkerSum.wLst.Where(q => q.wType == "IOU").FirstOrDefault().wCreditAmt ?? 0) / 100000000).ToString("#0.###") + " " + Lang.txtHundredm


                                            ,
                wOutStanding =
                                            ((_CreditControlMarkerSum.wLst.Where(q => q.wType == "IOU").FirstOrDefault().wOutStandingAmt ?? 0) / 100000000).ToString("#0.###") + " " + Lang.txtHundredm + " (" +
                                            (((_CreditControlMarkerSum.wLst.Where(q => q.wType == "IOU").FirstOrDefault().wOutStandingAmt ?? 0) /
                                                     ((_CreditControlMarkerSum.wLst.Where(q => q.wType == "IOU").FirstOrDefault().wCreditAmt ?? 0) == 0 ? 1 : (_CreditControlMarkerSum.wLst.Where(q => q.wType == "IOU").FirstOrDefault().wCreditAmt ?? 0)))
                                                      * 100).ToString("#0.###") + " % )"
                                            ,
                wExpire = ((_CreditControlMarkerSum.wLst.Where(q => q.wType == "IOU").FirstOrDefault().wExpireAmt ?? 0) / 100000000).ToString("#0.###") + " " + Lang.txtHundredm + " (" + (((_CreditControlMarkerSum.wLst.Where(q => q.wType == "IOU").FirstOrDefault().wExpireAmt ?? 0) /
                                                        ((_CreditControlMarkerSum.wLst.Where(q => q.wType == "IOU").FirstOrDefault().wCreditAmt ?? 0) == 0 ? 1 : (_CreditControlMarkerSum.wLst.Where(q => q.wType == "IOU").FirstOrDefault().wCreditAmt ?? 0))) * 100).ToString("#0.###") + " % )"
            };

            CreditMarkerSumSOData = new MarkerSum {
                wCredit =
                                                         ((_CreditControlMarkerSum.wLst.Where(q => q.wType == "SO").FirstOrDefault().wCreditAmt ?? 0) / 100000000).ToString("#0.###") + " " + Lang.txtHundredm


                                                ,
                wOutStanding =
                                                ((_CreditControlMarkerSum.wLst.Where(q => q.wType == "SO").FirstOrDefault().wOutStandingAmt ?? 0) / 100000000).ToString("#0.###") + " " + Lang.txtHundredm + " (" +
                                                (((_CreditControlMarkerSum.wLst.Where(q => q.wType == "SO").FirstOrDefault().wOutStandingAmt ?? 0) /
                                                         ((_CreditControlMarkerSum.wLst.Where(q => q.wType == "SO").FirstOrDefault().wCreditAmt ?? 0) == 0 ? 1 : (_CreditControlMarkerSum.wLst.Where(q => q.wType == "SO").FirstOrDefault().wCreditAmt ?? 0)))
                                                          * 100).ToString("#0.###") + " % )"
                                                ,
                wExpire = ((_CreditControlMarkerSum.wLst.Where(q => q.wType == "SO").FirstOrDefault().wExpireAmt ?? 0) / 100000000).ToString("#0.###") + " " + Lang.txtHundredm + " (" + (((_CreditControlMarkerSum.wLst.Where(q => q.wType == "SO").FirstOrDefault().wExpireAmt ?? 0) /
                                                            ((_CreditControlMarkerSum.wLst.Where(q => q.wType == "SO").FirstOrDefault().wCreditAmt ?? 0) == 0 ? 1 : (_CreditControlMarkerSum.wLst.Where(q => q.wType == "SO").FirstOrDefault().wCreditAmt ?? 0))) * 100).ToString("#0.###") + " % )"
            };


            CreditMarkerSumMthIntData = new MarkerSum {
                wCredit =
                                                             ((_CreditControlMarkerSum.wLst.Where(q => q.wType == "MTHINT").FirstOrDefault().wCreditAmt ?? 0) / 100000000).ToString("#0.###") + " " + Lang.txtHundredm


                                                    ,
                wOutStanding =
                                                    ((_CreditControlMarkerSum.wLst.Where(q => q.wType == "MTHINT").FirstOrDefault().wOutStandingAmt ?? 0) / 100000000).ToString("#0.###") + " " + Lang.txtHundredm + " (" +
                                                    (((_CreditControlMarkerSum.wLst.Where(q => q.wType == "MTHINT").FirstOrDefault().wOutStandingAmt ?? 0) /
                                                             ((_CreditControlMarkerSum.wLst.Where(q => q.wType == "MTHINT").FirstOrDefault().wCreditAmt ?? 0) == 0 ? 1 : (_CreditControlMarkerSum.wLst.Where(q => q.wType == "MTHINT").FirstOrDefault().wCreditAmt ?? 0)))
                                                              * 100).ToString("#0.###") + " % )"
                                                    ,
                wExpire = ((_CreditControlMarkerSum.wLst.Where(q => q.wType == "MTHINT").FirstOrDefault().wExpireAmt ?? 0) / 100000000).ToString("#0.###") + " " + Lang.txtHundredm + " (" + (((_CreditControlMarkerSum.wLst.Where(q => q.wType == "MTHINT").FirstOrDefault().wExpireAmt ?? 0) /
                                                                ((_CreditControlMarkerSum.wLst.Where(q => q.wType == "MTHINT").FirstOrDefault().wCreditAmt ?? 0) == 0 ? 1 : (_CreditControlMarkerSum.wLst.Where(q => q.wType == "MTHINT").FirstOrDefault().wCreditAmt ?? 0))) * 100).ToString("#0.###") + " % )"
            };

            SelectCreditControl(new Option() { Key = "ComingTabHeader", Title = ComingTabHeader });
            __spvm.UcList6VM.SelectedValue = "L";
            __spvm.UcList1VM.SelectedValue = "N";
            base.Preload();
        }

        private List<Option> __HorizontalDataLst;
        public List<Option> HorizontalDatalLst {
            get {
                __HorizontalDataLst = new List<Option>();
                __HorizontalDataLst.Add(new Option() { Key = "ComingTabHeader", Title = ComingTabHeader });
                __HorizontalDataLst.Add(new Option() { Key = "FollowTabHeader", Title = FollowTabHeader });
                __HorizontalDataLst.Add(new Option() { Key = "ExpireTabHeader", Title = ExpireTabHeader });
                __HorizontalDataLst.Add(new Option() { Key = "SolutionExpireTabHeader", Title = SolutionExpireTabHeader });
                __HorizontalDataLst.Add(new Option() { Key = "AppointmentExpireTabHeader", Title = AppointmentExpireTabHeader });
                __HorizontalDataLst.Add(new Option() { Key = "AllTabHeader", Title = AllTabHeader });
                return __HorizontalDataLst;
            }
            set {
                Set(() => HorizontalDatalLst, ref __HorizontalDataLst, value);
            }
        }

        private List<Option> __VerticalDataLst;
        public List<Option> VerticalDatalLst {
            get {
                __VerticalDataLst = new List<Option>();
                __VerticalDataLst.Add(new Option() { Key = "ComingTabHeader", Title = ComingTabHeader });
                __VerticalDataLst.Add(new Option() { Key = "ExpireTabHeader", Title = ExpireTabHeader });
                __VerticalDataLst.Add(new Option() { Key = "AppointmentExpireTabHeader", Title = AppointmentExpireTabHeader });
                __VerticalDataLst.Add(new Option() { Key = "FollowTabHeader", Title = FollowTabHeader });
                __VerticalDataLst.Add(new Option() { Key = "SolutionExpireTabHeader", Title = SolutionExpireTabHeader });
                __VerticalDataLst.Add(new Option() { Key = "AllTabHeader", Title = AllTabHeader });
                return __VerticalDataLst;
            }
            set {
                Set(() => VerticalDatalLst, ref __VerticalDataLst, value);
            }
        }

        private List<Option> __CreditControlLst;
        public List<Option> CreditControlLst {
            get {
                return __CreditControlLst;
            }
            set {
                Set(() => CreditControlLst, ref __CreditControlLst, value);
            }
        }

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    __spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList6,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemListName = Lang.global_txtAgentIdentity,
                        pUcList_ItemList = Share.Global.OptionLst.CreditControlSearchLst.IdentityOptions
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemListName = string.Empty,
                        pUcList_ItemList = Share.Global.OptionLst.CreditControlSearchLst.TypeOptions
                    });

                    // 標籤
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcList_ItemListName = Lang.wLabel,
                        pUcList_ItemList = Share.Global.OptionLst.CreditControlContactLabelLst.Options,
                        pUcList_SelectionMode = SelectionMode.Multiple
                    });

                    // 聯絡方式
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList4,
                        pSeq = 5,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemListName = Lang.wContactMethod,
                        pUcList_ItemList = Share.Global.OptionLst.CreidtControlContactsV2TypeLst.OptionsAll
                    });

                    // 接聽狀態
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList5,
                        pSeq = 6,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemListName = Lang.wResponseStatus,
                        pUcList_ItemList = Share.Global.OptionLst.CreidtControlDtlStaus.OptionsAll
                    });

                    __spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcDepartment,
                    });
                    List<Option> DepartmentResult = __spvm.UcDepartmentVM.DepartmentResult;
                    long? keyid = DepartmentResult.Where(a => a.Key == "CENTRALCREDIT").Select(s => s.KeyID).FirstOrDefault();
                    long defaultDeptRid = keyid.GetValueOrDefault();


                    //組別
                    //__spvm.SearchPanelModel.Add(new SearchPanelModel() {
                    //    pControl = SearchControl.UcList9,
                    //    pVisibility = true,
                    //    pSeq = 7,
                    //    //   pUcList_ItemList = SearchControl.,
                    //    pUcList_ItemList = LoadTeamOptionList(defaultDeptRid),// new List<Option>(),
                    //    pUcList_ItemListName = Lang.txtTeam,
                    //    pUcList_ShowType = UcListShowType.ComboBox,
                    //    pParentPanel = ParentPanel.NormalPanel
                    //});

                    //跟進人
                    __spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList10,
                        pVisibility = true,
                        pSeq = 8,
                        pUcList_ItemList = LoadAllTeamMemberList(),
                        pUcList_ItemListName = Lang.txtFollowByTitle,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });


                    // 關注戶口
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox1,
                        pSeq = 8,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtBookMarkCase,
                    });

                    // 群組
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox2,
                        pSeq = 8,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.wIsGroup,
                    });

                    // 專案
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox3,
                        pSeq = 8,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.wIsAttention,
                    });

                    // 小額
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox4,
                        pSeq = 8,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.wSmallAmount,
                    });

                    // HOLD佣出M
                    //__spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pControl = SearchControl.CheckBox5,
                    //    pSeq = 7,
                    //    pVisibility = true,
                    //    pParentPanel = ParentPanel.AdvPanel,
                    //    pCheckBox_Text = Lang.RollSourceType_HOLD_COMM,
                    //});

                    // 不顯示HOLD佣
                    //__spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pControl = SearchControl.CheckBox6,
                    //    pSeq = 8,
                    //    pVisibility = false,
                    //    pParentPanel = ParentPanel.AdvPanel,
                    //    pCheckBox_Text = Lang.txtNotShowHoldComm,
                    //});

                    // 有方案
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox6,
                        pSeq = 9,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtHasPlan,
                    });

                    // 無方案
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox7,
                        pSeq = 9,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtNoPlan,
                    });

                    // 額度屆滿
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox8,
                        pSeq = 9,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtCreditFull,
                    });

                    // 首次批額簽碼過期
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox9,
                        pSeq = 9,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtFirstCreditMarkerExpire,
                    });

                    // 未通報戶口
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox11,
                        pSeq = 10,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtNonNotice,
                    });

                    // 顯示所有(包括壞賬及凍結)
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox12,
                        pSeq = 10,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtCreditControlShowAll,
                    });

                    // 只顯示壞賬
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox13,
                        pSeq = 10,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtOnlyBadDebt,
                    });

                    // 只顯示凍結
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox14,
                        pSeq = 10,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtOnlyFreeze,
                    });

                    // 只有利息戶口顯示
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox16,
                        pSeq = 11,
                        pVisibility = false,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtOnlyInterest,
                    });

                    // 停息
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox17,
                        pSeq = 11,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.wStoreNoInt,
                    });

                    // 已過期單
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox18,
                        pSeq = 11,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtONLYOVERDUE,
                    });

                    // 扣除凍結數
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox19,
                        pSeq = 11,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtAmtWithoutFreeze,
                    });

                    //欠消費  OP#18519, 加顯示欠消費數
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox20,
                        pSeq = 11,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtArrearage,
                    });

                    //HOLD佣出M & 不顯示HOLD佣
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList3,
                        pSeq = 12,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcList_ItemListName = Lang.txtHoldComm,
                        pUcList_ItemList = Share.Global.OptionLst.CreidtControlContactsV2HoldCommLst.OptionsAll
                    });

                    //只有利息戶口
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList8,
                        pSeq = 13,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcList_ItemListName = Lang.txtShowInterest,
                        pUcList_ItemList = Share.Global.OptionLst.CreidtControlContactsV2ShowInterestLst.OptionsAll
                    });

                    //不達標次數
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange,
                        pSeq = 14,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = Lang.txtFailSolutionCount
                    });

                    //失聯次數
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange2,
                        pSeq = 15,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = Lang.txtDisConnectCount
                    });

                    //失聯天數
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange8,
                        pSeq = 16,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = Lang.txtDisConnectDay
                    });

                    //約見逹標次數 USE
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange9,
                        pSeq = 17,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = Lang.txtMeetingSuccessCount
                    });

                    //約見次數
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange3,
                        pSeq = 18,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = Lang.txtAppointmentCount
                    });

                    //過期天數
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange4,
                        pSeq = 19,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = Lang.txtDaysExp
                    });

                    //無還款天數
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange5,
                        pSeq = 20,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = Lang.txtNoReturnDay
                    });

                    //過期數
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange6,
                        pSeq = 21,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = Lang.wOverdueAmt
                    });

                    //罰息
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange7,
                        pSeq = 22,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = Lang.wPenalty
                    });

                    //約見狀態
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList7,
                        pSeq = 23,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcList_ItemListName = Lang.wAppointmentStatus,
                        pUcList_ItemList = Share.Global.OptionLst.CreditControlAppointmentStatusLst.Options_ALL
                    });

                    //約見日期
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 24,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pDatePeriod_txtDatePeriod = Lang.wAppointmentDate,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false
                    });

                    //跟進日期
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod2,
                        pSeq = 25,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pDatePeriod_txtDatePeriod = Lang.txtFollowDate,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false
                    });

                    //方案到期日
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod3,
                        pSeq = 26,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pDatePeriod_txtDatePeriod = Lang.txtSolutionExpire,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false
                    });

                    //過期單比例
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text1,
                        pSeq = 27,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pText_Text = Lang.txtOverdueOrderpercent
                    });

                    //過期數比例
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text2,
                        pSeq = 28,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pText_Text = Lang.txtOverdueAmtpercent
                    });

                    //批額過期日數
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text3,
                        pSeq = 29,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pText_Text = Lang.txtCreditExpDay
                    });
                }
                //Set FunctionCd Before CanConfig
                __spvm.ConfigFuncfionCd = this.FunctionCd;
                __spvm.CanConfig = true;

                if (__spvm != null) {


                    //__spvm.UcList9VM.PropertyChanged += UcList9VM_PropertyChanged;
                    //__spvm.UcList9VM.PropertyChanged += UcList9VM_PropertyChanged;




                }
                return __spvm;
            }
        }

        #region Binding
        private Visibility __VisComingTabHeader = Visibility.Visible;
        public Visibility VisComingTabHeader { get { return __VisComingTabHeader; } set { Set(() => VisComingTabHeader, ref __VisComingTabHeader, value); } }

        private Visibility __VisAppointmentExpireTabHeader = Visibility.Collapsed;
        public Visibility VisAppointmentExpireTabHeader { get { return __VisAppointmentExpireTabHeader; } set { Set(() => VisAppointmentExpireTabHeader, ref __VisAppointmentExpireTabHeader, value); } }

        private Visibility __VisExpireTabHeader = Visibility.Collapsed;
        public Visibility VisExpireTabHeader { get { return __VisExpireTabHeader; } set { Set(() => VisExpireTabHeader, ref __VisExpireTabHeader, value); } }

        private Visibility __VisFollowTabHeader = Visibility.Collapsed;
        public Visibility VisFollowTabHeader { get { return __VisFollowTabHeader; } set { Set(() => VisFollowTabHeader, ref __VisFollowTabHeader, value); } }

        private Visibility __VisSolutionExpireTabHeader = Visibility.Collapsed;
        public Visibility VisSolutionExpireTabHeader { get { return __VisSolutionExpireTabHeader; } set { Set(() => VisSolutionExpireTabHeader, ref __VisSolutionExpireTabHeader, value); } }

        private Visibility __VisAllTabHeader = Visibility.Collapsed;
        public Visibility VisAllTabHeader { get { return __VisAllTabHeader; } set { Set(() => VisAllTabHeader, ref __VisAllTabHeader, value); } }

        public string __AllTabHeader = string.Format("{0} ({1})", Lang.txtAll, 0);
        public string AllTabHeader { get { return __AllTabHeader; } set { Set(() => AllTabHeader, ref __AllTabHeader, string.Format("{0} ({1})", Lang.txtAll, value)); } }

        private string _HideColumns = "";
        public string HideColumns { get { return _HideColumns; } set { Set(() => HideColumns, ref _HideColumns, value); } }

        private Visibility _VisAgentListUnHiden = Visibility.Visible;
        public Visibility VisAgentListUnHiden { get { return _VisAgentListUnHiden; } set { Set(() => VisAgentListUnHiden, ref _VisAgentListUnHiden, value); } }

        private Visibility _VisAgentListHiden = Visibility.Collapsed;
        public Visibility VisAgentListHiden { get { return _VisAgentListHiden; } set { Set(() => VisAgentListHiden, ref _VisAgentListHiden, value); } }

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

        private CreditControlDtlViewModel __UcCreditControlDtlVM;
        public CreditControlDtlViewModel UcCreditControlDtlVM {
            get {
                if (__UcCreditControlDtlVM == null) {
                    __UcCreditControlDtlVM = new CreditControlDtlViewModel();
                    __UcCreditControlDtlVM.PropertyChanged += __UcCreditControlDtlVM_PropertyChanged;
                }
                return __UcCreditControlDtlVM;
            }
        }

        private GetCreditControlContact_ByAgentCodeInResult __ContactResult;
        public GetCreditControlContact_ByAgentCodeInResult ContactResult {
            get { return __ContactResult; }
            set { Set(() => ContactResult, ref __ContactResult, value); }
        }

        private GetCreditControlAgentResult __CreditAgent;
        public GetCreditControlAgentResult CreditAgent {
            get { return __CreditAgent; }
            set { Set(() => CreditAgent, ref __CreditAgent, value); }
        }

        private string _WrapPanelWidth = "60";
        public string WrapPanelWidth { get { return _WrapPanelWidth; } set { Set(() => WrapPanelWidth, ref _WrapPanelWidth, value); } }
        #endregion


        #region Data Binding
        private ObservableCollection<GetCreditControlAgentListV2Result> __AllDataAgent;
        public ObservableCollection<GetCreditControlAgentListV2Result> AllDataAgent {
            get { return __AllDataAgent; }
            set { Set(() => AllDataAgent, ref __AllDataAgent, value); }
        }


        private ObservableCollection<GetCreditControlAgentListV2Result> __ComingDataAgent;
        public ObservableCollection<GetCreditControlAgentListV2Result> ComingDataAgent {
            get { return __ComingDataAgent; }
            set { Set(() => ComingDataAgent, ref __ComingDataAgent, value); }
        }


        private ObservableCollection<GetCreditControlAgentListV2Result> __ExpireDataAgent;
        public ObservableCollection<GetCreditControlAgentListV2Result> ExpireDataAgent {
            get { return __ExpireDataAgent; }
            set { Set(() => ExpireDataAgent, ref __ExpireDataAgent, value); }
        }


        private ObservableCollection<GetCreditControlAgentListV2Result> __AppointmentExpireDataAgent;
        public ObservableCollection<GetCreditControlAgentListV2Result> AppointmentExpireDataAgent {
            get { return __AppointmentExpireDataAgent; }
            set { Set(() => AppointmentExpireDataAgent, ref __AppointmentExpireDataAgent, value); }
        }


        private ObservableCollection<GetCreditControlAgentListV2Result> __FollowDataAgent;
        public ObservableCollection<GetCreditControlAgentListV2Result> FollowDataAgent {
            get { return __FollowDataAgent; }
            set { Set(() => FollowDataAgent, ref __FollowDataAgent, value); }
        }


        private ObservableCollection<GetCreditControlAgentListV2Result> __SolutionExpireDataAgent;
        public ObservableCollection<GetCreditControlAgentListV2Result> SolutionExpireDataAgent {
            get { return __SolutionExpireDataAgent; }
            set { Set(() => SolutionExpireDataAgent, ref __SolutionExpireDataAgent, value); }
        }

        private fnGetCurrListByDateResult __CNYToHKDData;
        public fnGetCurrListByDateResult CNYToHKDData {
            get { return __CNYToHKDData; }
            set { Set(() => CNYToHKDData, ref __CNYToHKDData, value); }
        }


        private fnGetCurrListByDateResult __HKDToCNYData;
        public fnGetCurrListByDateResult HKDToCNYData {
            get { return __HKDToCNYData; }
            set { Set(() => HKDToCNYData, ref __HKDToCNYData, value); }
        }


        private MarkerSum __CreditMarkerSumIOUData = new MarkerSum();
        public MarkerSum CreditMarkerSumIOUData {
            get { return __CreditMarkerSumIOUData; }
            set { Set(() => CreditMarkerSumIOUData, ref __CreditMarkerSumIOUData, value); }
        }

        private MarkerSum __CreditMarkerSumSOData = new MarkerSum();
        public MarkerSum CreditMarkerSumSOData {
            get { return __CreditMarkerSumSOData; }
            set { Set(() => CreditMarkerSumSOData, ref __CreditMarkerSumSOData, value); }
        }

        private MarkerSum __CreditMarkerSumMthIntData = new MarkerSum();
        public MarkerSum CreditMarkerSumMthIntData {
            get { return __CreditMarkerSumMthIntData; }
            set { Set(() => CreditMarkerSumMthIntData, ref __CreditMarkerSumMthIntData, value); }
        }

        private GetCreditControlAgentListV2Result _SelectedAgentList;
        public GetCreditControlAgentListV2Result SelectedAgentList {
            get { return _SelectedAgentList; }
            set {
                Set(() => SelectedAgentList, ref _SelectedAgentList, value);

                if (SelectedAgentList != null) {
                    SelectedAgent(SelectedAgentList.wAgentCodeIn);
                }
            }
        }

        private object _SelectedCreditControl;
        public object SelectedCreditControl {
            get { return _SelectedCreditControl; }
            set {
                Set(() => SelectedCreditControl, ref _SelectedCreditControl, value);
                SelectCreditControl(SelectedCreditControl);
            }
        }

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

        private char __IsInterestOnly = 'N';
        public char IsInterestOnly {
            get { return __IsInterestOnly; }
            set {
                Set(() => IsInterestOnly, ref __IsInterestOnly, value);
            }
        }

        private bool __IsCreditControlDtlBusy = false;
        public bool IsCreditControlDtlBusy {
            get { return __IsCreditControlDtlBusy; }
            set { Set(() => IsCreditControlDtlBusy, ref __IsCreditControlDtlBusy, value); }
        }
        #endregion

        #region Command

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            __PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;
            if (string.IsNullOrEmpty(__spvm.UcList6VM.SelectedItem.Key)) {
                ShowMessage(DialogType.Warning, Lang.txtStatusPlsSelect + Lang.global_txtAgentIdentity);
                return false;
            }
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            base.Run_AddCommand();
        }

        public override void Run_Ext1Command() {
            if (UcCreditControlDtlVM.CreditControlAgent != null) {
                CreatePopup(typeof(PopupUploadFileView), "", new UploadFileModel() {
                    wRefRID = UcCreditControlDtlVM.CreditControlAgent.wAgentCodeIn,
                    wCategory = FileCategory.AGENT.ToString(),
                    wRefTable = "mAgent",
                    pShowType = (FileType.CC_DOC | FileType.ASSET | FileType.CONTRACT | FileType.RECORD)
                },
                    true, ActionType.INSERT);
                UcCreditControlDtlVM.Load_Document(UcCreditControlDtlVM.CreditControlAgent.wAgentCodeIn);
            }

            base.Run_Ext1Command();
        }

        public override bool Before_SaveCommand() {
            if (UcCreditControlDtlVM.LabelItemSource.Where(q => q.IsSelected == true && (q.Key == "FAILSOLUTION" || q.Key == "SOLUTION")).Count() > 1) {
                ShowMessage(DialogType.Error, Lang.txt_msgSelectError);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            if (UcCreditControlDtlVM.CreditControlAgent != null)
                SaveContact();
            base.Run_SaveCommand();
        }

        private ICommand _PopPageCommand;
        public ICommand PopPageCommand {
            get {
                if (_PopPageCommand == null) {
                    _PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param as object));
                }
                return _PopPageCommand;
            }
        }

        #endregion

        #region Event        
        private void SelectCreditControl(object sender) {

            if (sender != null) {
                Option _p = ((Option)sender);

                // __curSelectedType = _p.Key;

                switch (_p.Key) {
                    case "ComingTabHeader":
                        VisComingTabHeader = Visibility.Visible;
                        VisExpireTabHeader = VisAppointmentExpireTabHeader = VisFollowTabHeader = VisSolutionExpireTabHeader = VisAllTabHeader = Visibility.Collapsed;

                        if (ComingDataAgent != null)
                            ComingDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>(ComingDataAgent);
                        break;

                    case "ExpireTabHeader":
                        VisExpireTabHeader = Visibility.Visible;
                        VisComingTabHeader = VisAppointmentExpireTabHeader = VisFollowTabHeader = VisSolutionExpireTabHeader = VisAllTabHeader = Visibility.Collapsed;

                        if (ExpireDataAgent != null)
                            ExpireDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>(ExpireDataAgent);
                        break;

                    case "AppointmentExpireTabHeader":
                        VisAppointmentExpireTabHeader = Visibility.Visible;
                        VisComingTabHeader = VisExpireTabHeader = VisFollowTabHeader = VisSolutionExpireTabHeader = VisAllTabHeader = Visibility.Collapsed;

                        if (AppointmentExpireDataAgent != null)
                            AppointmentExpireDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>(AppointmentExpireDataAgent);
                        break;

                    case "FollowTabHeader":
                        VisFollowTabHeader = Visibility.Visible;
                        VisComingTabHeader = VisExpireTabHeader = VisAppointmentExpireTabHeader = VisSolutionExpireTabHeader = VisAllTabHeader = Visibility.Collapsed;

                        if (FollowDataAgent != null)
                            FollowDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>(FollowDataAgent);
                        break;

                    case "SolutionExpireTabHeader":
                        VisSolutionExpireTabHeader = Visibility.Visible;
                        VisComingTabHeader = VisExpireTabHeader = VisAppointmentExpireTabHeader = VisFollowTabHeader = VisAllTabHeader = Visibility.Collapsed;

                        if (SolutionExpireDataAgent != null)
                            SolutionExpireDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>(SolutionExpireDataAgent);
                        break;

                    case "AllTabHeader":
                        VisAllTabHeader = Visibility.Visible;
                        VisComingTabHeader = VisExpireTabHeader = VisAppointmentExpireTabHeader = VisFollowTabHeader = VisSolutionExpireTabHeader = Visibility.Collapsed;

                        if (AllDataAgent != null)
                            AllDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>(AllDataAgent);
                        break;
                }
            }
        }

        private void __UcCreditControlDtlVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wIsBookmark":
                    Set_BookMark();
                    break;

                case "wIsAttention":
                    Set_Attention();
                    break;

                case "wIsGroup":
                    Set_Group();
                    break;
            }
        }
        //private void UcList9VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "SelectedItem":
        //            if (sender != null && __spvm.UcList9VM != null && __spvm.UcList9VM.SelectedItem != null) {
        //                long _rowID = 0;
        //                long.TryParse(__spvm.UcList9VM.SelectedItem.Key, out _rowID);

        //                __spvm.UcList10VM.ItemList = LoadTeamMemberList(_rowID);
        //                __spvm.UcList10VM.SelectedItem = __spvm.UcList10VM.ItemList[0];
        //            }
        //            break;
        //        default:
        //            break;
        //    }


        //}
        #endregion

        #region Function
        private async void LoadData() {
            IsBusy = true;
            try {
                IsTotal = !string.IsNullOrEmpty(__spvm.UcList1VM.SelectedItem.Key) && __spvm.UcList1VM.SelectedItem.Key.First() == 'D';
                IsBadDebtOnly = (__spvm.wCheckBox12 ?? "").FirstOrDefault() == 'Y' ? 'B' : (__spvm.wCheckBox13 ?? "").FirstOrDefault();

                UcCreditControlDtlVM.IsBadDebtOnly = IsBadDebtOnly;
                UcCreditControlDtlVM.IsTotal = IsTotal;

                string _pLabel = string.Join(",", __spvm.UcList2VM.ItemList.Where(q => q.IsSelected == true).Select(s => s.Key.ToString()).ToArray());

                decimal _pOverdueOrderPc = 0, pOverdueAmtPc = 0;
                int pCreditExpDay = 0;
                decimal.TryParse(__spvm.wText1, out _pOverdueOrderPc);
                decimal.TryParse(__spvm.wText2, out pOverdueAmtPc);
                int.TryParse(__spvm.wText3, out pCreditExpDay);

                ClearData();

                GetCreditControlAgentListV2Rp _u = await __repository.GetCreditControlAgentListV2Async(new GetCreditControlAgentListV2Rt() {
                    pType = "ALL",
                    pAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn,
                    pShowSubsidiary = (__spvm.UcList6VM.SelectedItem.Key ?? "").FirstOrDefault(),
                    pShowType = (__spvm.UcList1VM.SelectedItem.Key ?? "").FirstOrDefault(),
                    pTeam = "",
                    pLabel = _pLabel,
                    pOnlyOverdue = (__spvm.wCheckBox18 ?? "").FirstOrDefault(),
                    pIsBookmark = (__spvm.wCheckBox1 ?? "").FirstOrDefault(),
                    pNotShowHoldComm = (__spvm.UcList3VM.SelectedItem.Key) == "N" ? 'Y' : 'N',

                    pFailFm = __spvm.UcIntRangeVM.wFmInt ?? -1,
                    pFailTo = __spvm.UcIntRangeVM.wToInt ?? -1,
                    pDisConnectFm = __spvm.UcIntRangeVM2.wFmInt ?? -1,
                    pDisConnectTo = __spvm.UcIntRangeVM2.wToInt ?? -1,
                    pAppointmentFm = __spvm.UcIntRangeVM3.wFmInt ?? -1,
                    pAppointmentTo = __spvm.UcIntRangeVM3.wToInt ?? -1,
                    pDayPassedFm = __spvm.UcIntRangeVM4.wFmInt ?? 0,
                    pDayPassedTo = __spvm.UcIntRangeVM4.wToInt ?? 0,
                    pNoReturnFm = __spvm.UcIntRangeVM5.wFmInt ?? 0,
                    pNoReturnTo = __spvm.UcIntRangeVM5.wToInt ?? 0,
                    pOutStandingPenaltyFm = __spvm.UcIntRangeVM7.wFmInt ?? 0,
                    pOutStandingPenaltyTo = __spvm.UcIntRangeVM7.wToInt ?? 0,
                    pOverdueFm = (__spvm.UcIntRangeVM6.wFmInt ?? 0) * 10000,
                    pOverdueTo = (__spvm.UcIntRangeVM6.wToInt ?? 0) * 10000,
                    pOverdueOrderPc = _pOverdueOrderPc,
                    pOverdueAmtPc = pOverdueAmtPc,
                    pCreditExpDay = pCreditExpDay,

                    pAppointmentDateFm = __spvm.UcDateTimePeriodVM.wFmDate,
                    pAppointmentDateTo = __spvm.UcDateTimePeriodVM.wToDate,
                    pFollowDateFm = __spvm.UcDateTimePeriod2VM.wFmDate,
                    pFollowDateTo = __spvm.UcDateTimePeriod2VM.wToDate,
                    pSolutionExpDateFm = __spvm.UcDateTimePeriod3VM.wFmDate,
                    pSolutionExpDateTo = __spvm.UcDateTimePeriod3VM.wToDate,

                    pBadDebtOnly = (__spvm.wCheckBox13 ?? "").FirstOrDefault(),
                    pInterestOnly = Char.Parse(__spvm.UcList8VM.SelectedItem.Key),
                    pFreezeOnly = (__spvm.wCheckBox14 ?? "").FirstOrDefault(),
                    pShowALL = (__spvm.wCheckBox12 ?? "").FirstOrDefault(),
                    pCheckPlan = (!string.IsNullOrEmpty(__spvm.wCheckBox7) && !string.IsNullOrEmpty(__spvm.wCheckBox6)) ? ((__spvm.wCheckBox6.First() == 'Y' && __spvm.wCheckBox7.First() == 'N') ? 'Y' : (__spvm.wCheckBox6.First() == 'N' && __spvm.wCheckBox7.First() == 'Y') ? 'N' : 'A') : 'A',
                    pAppointmentStatus = __spvm.UcList7VM.SelectedItem.Key,
                    pContactMethordType = __spvm.UcList4VM.SelectedItem.Key,
                    pResponseStatus = __spvm.UcList5VM.SelectedItem.Key,
                    pHaveStoreNoInt = (__spvm.wCheckBox17 ?? "").FirstOrDefault(),
                    pNonNotice = (__spvm.wCheckBox11 ?? "").FirstOrDefault(),
                    pSmallAmount = (__spvm.wCheckBox4 ?? "").FirstOrDefault(),
                    pAttention = (__spvm.wCheckBox3 ?? "").FirstOrDefault(),
                    pGroup = (__spvm.wCheckBox2 ?? "").FirstOrDefault(),
                    pCreditFull = (__spvm.wCheckBox8 ?? "").FirstOrDefault(),
                    pFirstCreditMarkerExpire = (__spvm.wCheckBox9 ?? "").FirstOrDefault(),
                    pHoldComm = Char.Parse(__spvm.UcList3VM.SelectedItem.Key),
                    pWithoutFreezeAmt = (__spvm.wCheckBox19 ?? "").FirstOrDefault(),
                    pDayMissingContactFm = __spvm.UcIntRangeVM8.wFmInt ?? 0,
                    pDayMissingContactTo = __spvm.UcIntRangeVM8.wToInt ?? 0,
                    pSuccessFm = __spvm.UcIntRangeVM9.wFmInt ?? -1,
                    pSuccessTo = __spvm.UcIntRangeVM9.wToInt ?? -1,
                    pLineGrp = LoginInfo.wLineGrp,//2017-05-18 R#30577 加上wLineGrp處理
                    pArrearage = (__spvm.wCheckBox20 ?? "").FirstOrDefault(), //2018-07-10 OP#18519, 信用監控V2及報表加顯示消費數
                    pTeamRid = 0,
                    pUsrRID = long.Parse(string.IsNullOrEmpty(__spvm.UcList10VM.SelectedItem.Key) ? "0" : __spvm.UcList10VM.SelectedItem.Key)
                });

                if (_u.wRecordCount > 0) {
                    Set_AgentList(CCTabType.ALL, new ObservableCollection<GetCreditControlAgentListV2Result>(_u.wLst.OrderBy(o => o.wStatus).ThenBy(o => o.wLineGrp).ThenBy(o => o.wAgentCode)));
                    Set_AgentList(CCTabType.COMING, new ObservableCollection<GetCreditControlAgentListV2Result>(_u.wLst.OrderBy(o => o.wStatus).ThenBy(o => o.wLineGrp).ThenBy(o => o.wAgentCode)));
                    Set_AgentList(CCTabType.EXPIRE, new ObservableCollection<GetCreditControlAgentListV2Result>(_u.wLst.OrderBy(o => o.wStatus).ThenBy(o => o.wLineGrp).ThenBy(o => o.wAgentCode)));
                    Set_AgentList(CCTabType.APPOINTMENT, new ObservableCollection<GetCreditControlAgentListV2Result>(_u.wLst.OrderBy(o => o.wStatus).ThenBy(o => o.wLineGrp).ThenBy(o => o.wAgentCode)));
                    Set_AgentList(CCTabType.FOLLOW, new ObservableCollection<GetCreditControlAgentListV2Result>(_u.wLst.OrderBy(o => o.wStatus).ThenBy(o => o.wLineGrp).ThenBy(o => o.wAgentCode)));
                    Set_AgentList(CCTabType.SOLUTIONEXP, new ObservableCollection<GetCreditControlAgentListV2Result>(_u.wLst.OrderBy(o => o.wStatus).ThenBy(o => o.wLineGrp).ThenBy(o => o.wAgentCode)));
                    if (__spvm != null) {
                        __spvm.ShowShortSearchPanel();
                    }
                    SelectCreditControl(new Option() { Key = "ComingTabHeader", Title = ComingTabHeader });
                } else {
                    AllDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>();
                    ComingDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>();
                    ExpireDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>();
                    AppointmentExpireDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>();
                    FollowDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>();
                    SolutionExpireDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>();

                    AllTabHeader = "0";
                    ComingTabHeader = "0";
                    ExpireTabHeader = "0";
                    AppointmentExpireTabHeader = "0";
                    FollowTabHeader = "0";
                    SolutionExpireTabHeader = "0";

                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                CreditControlLst = HorizontalDatalLst;
                IsBusy = false;
            }
        }

        private void Set_AgentList(CCTabType pTabType, ObservableCollection<GetCreditControlAgentListV2Result> pData) {
            Char _subsidiaryMode = (__spvm.UcList1VM.SelectedItem.Key ?? "").FirstOrDefault();

            switch (pTabType) {
                case CCTabType.ALL:
                    AllDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>(pData);
                    AllTabHeader = pData.Count.ToString();
                    break;
                case CCTabType.COMING:
                    ComingDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>(pData.Where(q => q.wIsComing == "Y"));
                    ComingTabHeader = pData.Where(q => q.wIsComing == "Y").Count().ToString();
                    break;
                case CCTabType.EXPIRE:
                    ExpireDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>(pData.Where(q => q.wIsExprie == "Y"));
                    ExpireTabHeader = pData.Where(q => q.wIsExprie == "Y").Count().ToString();
                    break;
                case CCTabType.APPOINTMENT:
                    AppointmentExpireDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>(pData.Where(q => q.wIsAppointmentExpire == "Y"));
                    AppointmentExpireTabHeader = pData.Where(q => q.wIsAppointmentExpire == "Y").Count().ToString();
                    break;
                case CCTabType.FOLLOW:
                    FollowDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>(pData.Where(q => q.wIsFollow == "Y"));
                    FollowTabHeader = pData.Where(q => q.wIsFollow == "Y").Count().ToString();
                    break;
                case CCTabType.SOLUTIONEXP:
                    SolutionExpireDataAgent = new ObservableCollection<GetCreditControlAgentListV2Result>(pData.Where(q => q.wIsSolutionExpire == "Y"));
                    SolutionExpireTabHeader = pData.Where(q => q.wIsSolutionExpire == "Y").Count().ToString();
                    break;
            }
        }
        private async void Refresh_Agent(string pAgentCodeIn) {
            string _pLabel = string.Join(",", __spvm.UcList2VM.ItemList.Where(q => q.IsSelected == true).Select(s => s.Key.ToString()).ToArray());
            decimal _pOverdueOrderPc = 0, pOverdueAmtPc = 0;
            int pCreditExpDay = 0;
            decimal.TryParse(__spvm.wText1, out _pOverdueOrderPc);
            decimal.TryParse(__spvm.wText2, out pOverdueAmtPc);
            int.TryParse(__spvm.wText3, out pCreditExpDay);

            GetCreditControlAgentListV2Rp _u = await __repository.GetCreditControlAgentListV2Async(new GetCreditControlAgentListV2Rt() {
                pType = "ALL",
                pAgentCodeIn = pAgentCodeIn,
                pShowSubsidiary = (__spvm.UcList6VM.SelectedItem.Key ?? "").FirstOrDefault(),
                pShowType = (__spvm.UcList1VM.SelectedItem.Key ?? "").FirstOrDefault(),
                pTeam = "",
                pLabel = _pLabel,
                pOnlyOverdue = (__spvm.wCheckBox18 ?? "").FirstOrDefault(),
                pIsBookmark = (__spvm.wCheckBox1 ?? "").FirstOrDefault(),
                pNotShowHoldComm = (__spvm.UcList3VM.SelectedItem.Key) == "N" ? 'Y' : 'N',

                pFailFm = __spvm.UcIntRangeVM.wFmInt ?? -1,
                pFailTo = __spvm.UcIntRangeVM.wToInt ?? -1,
                pDisConnectFm = __spvm.UcIntRangeVM2.wFmInt ?? -1,
                pDisConnectTo = __spvm.UcIntRangeVM2.wToInt ?? -1,
                pAppointmentFm = __spvm.UcIntRangeVM3.wFmInt ?? -1,
                pAppointmentTo = __spvm.UcIntRangeVM3.wToInt ?? -1,
                pDayPassedFm = __spvm.UcIntRangeVM4.wFmInt ?? 0,
                pDayPassedTo = __spvm.UcIntRangeVM4.wToInt ?? 0,
                pNoReturnFm = __spvm.UcIntRangeVM5.wFmInt ?? 0,
                pNoReturnTo = __spvm.UcIntRangeVM5.wToInt ?? 0,
                pOutStandingPenaltyFm = __spvm.UcIntRangeVM7.wFmInt ?? 0,
                pOutStandingPenaltyTo = __spvm.UcIntRangeVM7.wToInt ?? 0,
                pOverdueFm = (__spvm.UcIntRangeVM6.wFmInt ?? 0) * 10000,
                pOverdueTo = (__spvm.UcIntRangeVM6.wToInt ?? 0) * 10000,
                pOverdueOrderPc = _pOverdueOrderPc,
                pOverdueAmtPc = pOverdueAmtPc,
                pCreditExpDay = pCreditExpDay,

                pAppointmentDateFm = __spvm.UcDateTimePeriodVM.wFmDate,
                pAppointmentDateTo = __spvm.UcDateTimePeriodVM.wToDate,
                pFollowDateFm = __spvm.UcDateTimePeriod2VM.wFmDate,
                pFollowDateTo = __spvm.UcDateTimePeriod2VM.wToDate,
                pSolutionExpDateFm = __spvm.UcDateTimePeriod3VM.wFmDate,
                pSolutionExpDateTo = __spvm.UcDateTimePeriod3VM.wToDate,

                pBadDebtOnly = (__spvm.wCheckBox13 ?? "").FirstOrDefault(),
                pInterestOnly = Char.Parse(__spvm.UcList8VM.SelectedItem.Key),
                pFreezeOnly = (__spvm.wCheckBox14 ?? "").FirstOrDefault(),
                pShowALL = (__spvm.wCheckBox12 ?? "").FirstOrDefault(),
                pCheckPlan = (!string.IsNullOrEmpty(__spvm.wCheckBox7) && !string.IsNullOrEmpty(__spvm.wCheckBox6)) ? ((__spvm.wCheckBox6.First() == 'Y' && __spvm.wCheckBox7.First() == 'N') ? 'Y' : (__spvm.wCheckBox6.First() == 'N' && __spvm.wCheckBox7.First() == 'Y') ? 'N' : 'A') : 'A',
                pAppointmentStatus = __spvm.UcList7VM.SelectedItem.Key,
                pContactMethordType = __spvm.UcList4VM.SelectedItem.Key,
                pResponseStatus = __spvm.UcList5VM.SelectedItem.Key,
                pHaveStoreNoInt = (__spvm.wCheckBox17 ?? "").FirstOrDefault(),
                pNonNotice = (__spvm.wCheckBox11 ?? "").FirstOrDefault(),
                pSmallAmount = (__spvm.wCheckBox4 ?? "").FirstOrDefault(),
                pAttention = (__spvm.wCheckBox3 ?? "").FirstOrDefault(),
                pGroup = (__spvm.wCheckBox2 ?? "").FirstOrDefault(),
                pCreditFull = (__spvm.wCheckBox8 ?? "").FirstOrDefault(),
                pFirstCreditMarkerExpire = (__spvm.wCheckBox9 ?? "").FirstOrDefault(),
                pWithoutFreezeAmt = (__spvm.wCheckBox19 ?? "").FirstOrDefault(),
                pHoldComm = Char.Parse(__spvm.UcList3VM.SelectedItem.Key),
                pDayMissingContactFm = __spvm.UcIntRangeVM8.wFmInt ?? 0,
                pDayMissingContactTo = __spvm.UcIntRangeVM8.wToInt ?? 0,
                pSuccessFm = __spvm.UcIntRangeVM9.wFmInt ?? -1,
                pSuccessTo = __spvm.UcIntRangeVM9.wToInt ?? -1,
                pLineGrp = LoginInfo.wLineGrp,//2017-05-18 R#30577 加上wLineGrp處理           
                pTeamRid = 0,
                pUsrRID = long.Parse(string.IsNullOrEmpty(__spvm.UcList10VM.SelectedItem.Key) ? "0" : __spvm.UcList10VM.SelectedItem.Key)
            });

            if (_u.wRecordCount > 0) {
                //Check BlackList                
                GetCreditControlAgentListV2Result _record = AllDataAgent.Where(q => q.wAgentCodeIn == pAgentCodeIn).FirstOrDefault();

                _record.wIsBlackList = _u.wLst.FirstOrDefault().wIsBlackList;
                _record.wIsBookmark = _u.wLst.FirstOrDefault().wIsBookmark;

                _record.wIsComing = _u.wLst.FirstOrDefault().wIsComing;
                _record.wIsExprie = _u.wLst.FirstOrDefault().wIsExprie;
                _record.wIsAppointmentExpire = _u.wLst.FirstOrDefault().wIsAppointmentExpire;
                _record.wIsFollow = _u.wLst.FirstOrDefault().wIsFollow;
                _record.wIsSolutionExpire = _u.wLst.FirstOrDefault().wIsSolutionExpire;

                _record.wStatus = _u.wLst.FirstOrDefault().wStatus;
                _record.wLatestContactDT = _u.wLst.FirstOrDefault().wLatestContactDT;
                _record.wFirstFollowDt = _u.wLst.FirstOrDefault().wFirstFollowDt;

                Set_AgentList(CCTabType.ALL, AllDataAgent);
                Set_AgentList(CCTabType.COMING, AllDataAgent);
                Set_AgentList(CCTabType.EXPIRE, AllDataAgent);
                Set_AgentList(CCTabType.APPOINTMENT, AllDataAgent);
                Set_AgentList(CCTabType.FOLLOW, AllDataAgent);
                Set_AgentList(CCTabType.SOLUTIONEXP, AllDataAgent);

                if (UcCreditControlDtlVM.CreditControlAgent != null) {
                    SelectedAgent(pAgentCodeIn);
                }

            } else {
                UcCreditControlDtlVM.CreditControlAgent = null;
            }
            IsBusy = false;
        }

        private void SelectedAgent(string pAgentCodeIn) {
            IsCreditControlDtlBusy = true;
            try {
                UcCreditControlDtlVM.SelectedAgent(pAgentCodeIn);
            } finally {
                IsCreditControlDtlBusy = false;
            }
        }

        private void Set_BookMark() {
            Check_ActionCodeProcess("BOOKMARK", null);
        }
        private void Set_Attention() {
            Check_ActionCodeProcess("ATTENTION", null);
        }

        private void Set_Group() {
            Check_ActionCodeProcess("GROUP", null);
        }

        private async void Set_BookMark(SetCreditControlBookmarkRt pRt) {
            IsBusy = true;
            SetCreditControlBookmarkRp _u = await __repository.SetCreditControlBookmarkAsync(pRt);
            if (_u.ErrCode == 0) {
                Refresh_Agent(pRt.pGetCreditControlBookmarkResult.FirstOrDefault().wAgentCodeIn);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + " " + _u.msg);
                IsBusy = false;
            }
        }

        private async void SaveContact(bool pDel = false) {
            IsCreditControlDtlBusy = true;
            bool _isChangeFollowTime = false;
            try {
                if (UcCreditControlDtlVM.CreditControlAgent != null) {
                    UcCreditControlDtlVM.SetDataBeforeSave();
                    ContactResult = UcCreditControlDtlVM.ContactDtlResult;
                    ContactResult.wShift = char.Parse(LoginInfo.wInputShift);
                    ContactResult.wUpdBy = base.UpdateUserRid ?? 0;
                    if (ContactResult.wFollowDateTime != null && ((ContactResult.wFollowDateTime ?? DateTime.UtcNow.AddHours(8)).Date - DateTime.UtcNow.AddHours(8).Date).Days > 0) {
                        _isChangeFollowTime = true;
                    }

                    if (UcCreditControlDtlVM.wSolutionExpDate == null) {
                        ContactResult.wSolutionExtDay = 0;
                    }

                    List<GetCreditControlContactDtlResult> _Dtl = new List<GetCreditControlContactDtlResult>();
                    int _Seq = 0;
                    foreach (Option item in UcCreditControlDtlVM.LabelItemSource.Where(q => q.IsSelected == true)) {
                        _Dtl.Add(new GetCreditControlContactDtlResult() {
                            wLabel = item.Key,
                            wSeqNo = _Seq,
                            wUpdBy = UpdateUserRid ?? 0,
                            wUpdDt = DateTime.UtcNow.AddHours(8)
                        });

                        _Seq++;
                    }

                    if (_Dtl.Count == 0) {
                        _Dtl.Add(new GetCreditControlContactDtlResult() {
                            wLabel = "",
                            wSeqNo = 0,
                            wUpdBy = UpdateUserRid ?? 0,
                            wUpdDt = DateTime.UtcNow.AddHours(8)
                        });
                    }
                    CreditAgent = UcCreditControlDtlVM.CreditControlAgent;

                    SetCreditControlContactRp _rtn = await __repository.SetCreditControlContactAsync(new SetCreditControlContactRt() {
                        bActionType = 'I',
                        bMainCompNo = LoginInfo.wCompMainNo,
                        pCreditControlContact = new List<GetCreditControlContact_ByRowIDResult>() {
                    new GetCreditControlContact_ByRowIDResult() {
                        RowID = -1,
                        wStatus = 'A',
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCurDateTime = Share.Utils.Now,
                        wShift = (LoginInfo.wInputShift??"").FirstOrDefault(),
                        wAgentCodeIn= ContactResult.wAgentCodeIn,
                        wContactPersonRID = ContactResult.wContactPersonRID,
                        wType = ContactResult.wType,
                        wCallNo = ContactResult.wCallNo,
                        wLocation =ContactResult.wLocation,
                        wContactDate = ContactResult.wContactDate??DateTime.UtcNow.AddHours(8),
                        wResponse = ContactResult.wResponse,
                        wSolution = ContactResult.wSolution,
                        wRemark = ContactResult.wRemark,
                        wFollowDateTime = ContactResult.wFollowDateTime,
                        wAppointmentDate = ContactResult.wAppointmentDate,
                        wSolutionExpDate = ContactResult.wSolutionExpDate,
                        wUpdBy = UpdateUserRid ?? 0,
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wAppointmentStatus = ContactResult.wAppointmentStatus,
                        wSolutionExtDay = ContactResult.wSolutionExtDay,
                        wResponseStatus = ContactResult.wResponseStatus,
                        wExpContactDate = ContactResult.wExpContactDate,
                        wCannotContactDate = ContactResult.wCannotContactDate,
                        wAppointmentDay =ContactResult.wAppointmentDay,
                        wIsNotice = ContactResult.wIsNotice,
                        wIsSolution = ContactResult.wIsSolution,
                        wIsFailSolution = ContactResult.wIsFailSolution,
                        wPeriodCodeIn = LoginInfo.wPeriodCodeIn.Trim(),
                        wIsCreditContract = ContactResult.wIsCreditContract,
                        wIsCashCheckNotice = ContactResult.wIsCashCheckNotice,
                        wIsCheckNotice = ContactResult.wIsCheckNotice,
                        wIsPromissoryNote= ContactResult.wIsPromissoryNote,
                        wIsCheck= ContactResult.wIsCheck
                    }
                     }.ToArray()
                        ,
                        pCreditControlContactDtl = _Dtl.ToArray()

                    });
                    if (_rtn.ErrCode == 0) {
                        ParamOut = new ModelBase() { bAgentCodeIn = ContactResult.wAgentCodeIn };
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                        // Update Last Contact Date and Status [Following Date - Now] > 0
                        _SelectedAgentList.wLatestContactDT = DateTime.UtcNow.AddHours(8);

                        if (_isChangeFollowTime) {
                            _SelectedAgentList.wStatus = "T";
                        } else {
                            _SelectedAgentList.wStatus = "A";
                        }

                        /*
                        UcCreditControlDtlVM.Load_CreditControlContract(ContactResult.wAgentCodeIn);
                        ContactResult.RowID = _rtn.wLst.FirstOrDefault().RowID ?? 0;
                        UcCreditControlDtlVM.UcCreditTabItemVM.Load_ContactHistory(ContactResult.wAgentCodeIn);

                        SelectedAgent(ContactResult.wAgentCodeIn);

                        //2018-06-07 版面每次SAVE後都要User refresh一下，User當然可以不refresh
                        Run_Base_Command(CommandLst.SearchCommand);
                        */
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0}({1})", Lang.global_msgFail, _rtn.ErrCode) + "\n" + _rtn.msg);
                    }
                }
            } finally {
                IsCreditControlDtlBusy = false;
            }
        }

        private void Pop_Page(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();
            object _pRecord = (pValue as object[]).Count() > 1 ? (pValue as object[])[1] : null;


            string _agentCodeIn = string.Empty;

            if (_pPage != "FxRateDtl") {
                _agentCodeIn = ((GetCreditControlAgentListV2Result)_pRecord).wAgentCodeIn;
            }

            var _GridView = new GridView();
            #region Define GridViewColumn
            // Template
            GridViewColumn _Col_wFxRate = new GridViewColumn { Header = Lang.global_txtDayRate, DisplayMemberBinding = new Binding("wFxRate") { StringFormat = ConstantString.STR_RATE_FORMAT } };
            GridViewColumn _Col_wFrmCurrCode = new GridViewColumn { Header = Lang.txtFr, DisplayMemberBinding = new Binding("wCurr") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wToCurrCode = new GridViewColumn { Header = Lang.txtTo, DisplayMemberBinding = new Binding("wToCurr") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };

            GridViewColumn _Col_wAgentCode = new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode") as DataTemplate };
            GridViewColumn _Col_wAgentCName = new GridViewColumn { Header = Lang.global_txtCName, DisplayMemberBinding = new Binding("wCName") };
            GridViewColumn _Col_wFreezeAmt = new GridViewColumn { Header = Lang.wFreezeAmt, DisplayMemberBinding = new Binding("wFreezeAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            #endregion Define GridViewColumn

            CreditAgent = UcCreditControlDtlVM.CreditControlAgent;

            switch (_pPage) {
                case "FxRateDtl":
                    #region "FxRateDtl"
                    _GridView.Columns.Add(_Col_wFrmCurrCode);
                    _GridView.Columns.Add(_Col_wToCurrCode);
                    _GridView.Columns.Add(_Col_wFxRate);

                    GetCurrListByDateRp __PopupGetCurrListByDateRp = __repository.GetCurrListByDate();

                    if (__PopupGetCurrListByDateRp.wRecordCount > 0) {
                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(__PopupGetCurrListByDateRp.wLst),
                            pTitle = Lang.txtDetailInfo
                        });
                    }
                    #endregion "FxRateDtl"
                    break;

                case "IOUOutstanding_ALL":
                    CreatePopup(typeof(CCAgentIOUOsView), "", new AgentCreditControlModel() { bAgentCodeIn = _agentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N', pOverdueOnly = 'N', pPenaltyOnly = 'N', pBadDebtOnly = IsBadDebtOnly }, true);
                    break;

                case "IOUOutstanding_Overdue":
                    CreatePopup(typeof(CCAgentIOUOsView), "", new AgentCreditControlModel() { bAgentCodeIn = _agentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N', pOverdueOnly = 'Y', pPenaltyOnly = 'N', pBadDebtOnly = IsBadDebtOnly }, true);
                    break;

                case "IOUOutstanding_Penalty":
                    CreatePopup(typeof(CCAgentIOUOsView), "", new AgentCreditControlModel() { bAgentCodeIn = _agentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N', pPenaltyOnly = 'Y' }, true);
                    break;

                case "Pop_FreezeDtl":
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wFreezeAmt);
                    _GridView.Columns.Add(_Col_wCurrCode);

                    char _IncludeSubsidiary = ((GetCreditControlAgentListV2Result)_pRecord).wShowType != 'D' && ((GetCreditControlAgentListV2Result)_pRecord).wShowSubsidiary != 'S' ? 'N' : 'D';
                    GetCreditControl_FreezeV2Rp _PopFreezeDtl = __repository.GetCreditControl_FreezeV2(new GetCreditControl_FreezeRt() {
                        pAgentCodeIn = ((GetCreditControlAgentListV2Result)_pRecord).wAgentCodeIn,
                        pIsFreezed = 'Y',
                        pShowSubsidiary = _IncludeSubsidiary
                    });

                    if (_PopFreezeDtl.msg == "OK") {
                        if (_PopFreezeDtl.wRecordCount > 0) {
                            CreatePopup(typeof(View.Popup.PopupCreditControlListView), "",
                            new PopupCreditControlListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopFreezeDtl.wLst),
                                pTitle = Lang.txtDetailInfo,
                                pAgentCodeIn = _agentCodeIn,
                                pIsFreezed = 'Y',
                                pShowSubsidiary = _IncludeSubsidiary,
                                pCompNo = 0,
                                pPage = _pPage
                            },
                            true, ActionType.INSERT);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopFreezeDtl.msg);
                    }



                    //CreatePopup(typeof(CCAgentFreezeView), "CCLst_Freeze", new AgentCreditControlModel() { bAgentCodeIn = _pValue, pIncludeSubsidiary = _IncludeSubsidiary, pIsFreezed = 'N' }, true);
                    break;
                case "Pop_Arrearage":
                    CreatePopup(typeof(CCAgentIOUArView), "", new AgentCreditControlModel() { bAgentCodeIn = _agentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N', pPenaltyOnly = 'Y' }, true);
                    break;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            CreditAgent = UcCreditControlDtlVM.CreditControlAgent;

            switch (pFunctionCd) {
                case ViewModelCode.CREDITCONTROLLSTV2:

                    switch (pActionType) {
                        #region BOOKMARK
                        case "BOOKMARK":
                            if (CreditAgent.wBookmarkTeam == null) {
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
                                                wAgentCodeIn = CreditAgent.wAgentCodeIn,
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
                                GetCreditControlBookmarkRp _u = __repository.GetCreditControlBookmark(new GetCreditControlBookmarkRt() { pAgentCodeIn = CreditAgent.wAgentCodeIn, pType = "AGENT", pBookmarkTeam = 'A' });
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
                                    UcCreditControlDtlVM.Load_AgentData(CreditAgent.wAgentCodeIn);
                                }

                            }
                            break;
                        #endregion

                        #region ATTENTION
                        case "ATTENTION":
                            if (CreditAgent.wAttentionTeam == null) {
                                //Create Attention
                                Set_BookMark(new SetCreditControlBookmarkRt() {
                                    bActionType = 'I',
                                    bMainCompNo = LoginInfo.wCompMainNo,
                                    pGetCreditControlBookmarkResult = new List<GetCreditControlBookmarkResult>() {
                                                new GetCreditControlBookmarkResult() {
                                                    wCompNo = LoginInfo.wCompNo,
                                                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                                                    wCageCodeIn = LoginInfo.wCageCodeIn,
                                                    wType = "AGENT",
                                                    wAgentCodeIn = UcCreditControlDtlVM.CreditControlAgent.wAgentCodeIn,
                                                    wBookmarkStaff = UpdateUserRid ?? 0,
                                                    wBookmarkTeam = 'B',
                                                    wActive = 'A',
                                                    wUpdBy = UpdateUserRid ?? 0,
                                                    wUpdDt = DateTime.UtcNow.AddHours(8),
                                                    wDate = DateTime.UtcNow.AddHours(8),
                                                    wShift =(LoginInfo.wInputShift??"").FirstOrDefault()
                                                }
                                            }.ToArray()
                                });
                            } else {
                                //Del Attention
                                GetCreditControlBookmarkRp _u = __repository.GetCreditControlBookmark(new GetCreditControlBookmarkRt() { pAgentCodeIn = CreditAgent.wAgentCodeIn, pType = "AGENT", pBookmarkTeam = 'B' });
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
                                    UcCreditControlDtlVM.Load_AgentData(UcCreditControlDtlVM.CreditControlAgent.wAgentCodeIn);
                                }
                            }
                            break;
                        #endregion

                        #region GROUP
                        case "GROUP":
                            if (CreditAgent.wGroupTeam == null) {
                                //Create Group
                                Set_BookMark(new SetCreditControlBookmarkRt() {
                                    bActionType = 'I',
                                    bMainCompNo = LoginInfo.wCompMainNo,
                                    pGetCreditControlBookmarkResult = new List<GetCreditControlBookmarkResult>() {
                                                new GetCreditControlBookmarkResult() {
                                                    wCompNo = LoginInfo.wCompNo,
                                                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                                                    wCageCodeIn = LoginInfo.wCageCodeIn,
                                                    wType = "AGENT",
                                                    wAgentCodeIn = UcCreditControlDtlVM.CreditControlAgent.wAgentCodeIn,
                                                    wBookmarkStaff = UpdateUserRid ?? 0,
                                                    wBookmarkTeam = 'G',
                                                    wActive = 'A',
                                                    wUpdBy = UpdateUserRid ?? 0,
                                                    wUpdDt = DateTime.UtcNow.AddHours(8),
                                                    wDate = DateTime.UtcNow.AddHours(8),
                                                    wShift =(LoginInfo.wInputShift??"").FirstOrDefault()
                                                }
                                            }.ToArray()
                                });
                            } else {
                                //Del Group
                                GetCreditControlBookmarkRp _u = __repository.GetCreditControlBookmark(new GetCreditControlBookmarkRt() { pAgentCodeIn = CreditAgent.wAgentCodeIn, pType = "AGENT", pBookmarkTeam = 'G' });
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
                                    UcCreditControlDtlVM.Load_AgentData(UcCreditControlDtlVM.CreditControlAgent.wAgentCodeIn);
                                }
                            }
                            break;
                            #endregion
                    }
                    break;
            }

            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }

        private void OnAgentListHidenCommand() {
            if (VisAgentListUnHiden == Visibility.Visible) {
                VisAgentListUnHiden = Visibility.Collapsed;
                VisAgentListHiden = Visibility.Visible;
                WrapPanelWidth = "30";
                HideColumns = "";
                CreditControlLst = new List<Option>(VerticalDatalLst);
            } else {
                VisAgentListUnHiden = Visibility.Visible;
                VisAgentListHiden = Visibility.Collapsed;
                WrapPanelWidth = "60";
                HideColumns = "3,4,5,6,7";
                CreditControlLst = new List<Option>(HorizontalDatalLst);
            }
        }
        private List<Option> LoadTeamOptionList(long pDeptId) {
            List<Option> _opLst = new List<Option>();
            try {

                Base.BaseService.GetTeamList_BaseRp _rp = new Base.BaseService.GetTeamList_BaseRp();
                var _bRepository = new Base.Service.BaseRepository();
                Base.BaseService.GetTeamList_BaseRt _Rt = new Base.BaseService.GetTeamList_BaseRt() { pTeamName = "", pLineGrp = LoginInfo.wLineGrp, pDeptCode = "", pStatus = "A", pDeptRID = pDeptId };
                _rp = _bRepository.GetTeamList_Base(_Rt);
                Base.BaseService.GetTeamList_BaseResult[] teamLst = _rp.wLst;

                //     List<Option> _opLst = new List<Option>();
                //     GetTeamList_MarketingRt _rt = new GetTeamList_MarketingRt() { pLineGrp = LoginInfo.wLineGrp, pStatus = "A", pDeptRID = pDeptId };
                //    GetTeamList_MarketingRp _rp = _repository.GetTeamList_Marketing(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        _opLst = (from o in _rp.wLst
                                  select new Option {
                                      Key = o.RowID.ToString(),
                                      Title = o.wName
                                  }).ToList();
                        _opLst.Insert(0, new Option() { Key = "", Title = Lang.All });
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }

                return _opLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
                return _opLst;
            }
        }

        private List<Option> LoadTeamMemberList(long teamRid) {
            List<Option> _opLst = new List<Option>();

            if (teamRid == 0) {
                _opLst = (from o in __AllTeamMemberList
                          select new Option {
                              Key = o.wUsrRID.ToString(),
                              Title = o.wCName
                          }).ToList();
                _opLst.Insert(0, new Option() { Key = "", Title = Lang.All });
                return _opLst;
            } else {
                List<GetTeamMemberList_CreditControlResult> TeamMemberList = __AllTeamMemberList.Where(a => a.wTeamRID == teamRid).ToList();


                _opLst = (from o in TeamMemberList
                          select new Option {
                              Key = o.wUsrRID.ToString(),
                              Title = o.wCName
                          }).ToList();

                _opLst.Insert(0, new Option() { Key = "", Title = Lang.All });


            }
            return _opLst;

        }

        private List<Option> LoadAllTeamMemberList() {
            List<Option> _opLst = new List<Option>();
            try {

                GetTeamMemberList_CreditControlRp _rp = new GetTeamMemberList_CreditControlRp();

                GetTeamMemberList_CreditControlRt _Rt = new GetTeamMemberList_CreditControlRt() { pTeamRid = 0 };
                _rp = __repository.GetTeamMemberList_CreditControl(_Rt);

                //     List<Option> _opLst = new List<Option>();
                //     GetTeamList_MarketingRt _rt = new GetTeamList_MarketingRt() { pLineGrp = LoginInfo.wLineGrp, pStatus = "A", pDeptRID = pDeptId };
                //    GetTeamList_MarketingRp _rp = _repository.GetTeamList_Marketing(_rt); 
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        __AllTeamMemberList = _rp.wLst.Where(s => s.wDept == "CENTRALCREDIT").ToList();

                        _opLst = (from o in __AllTeamMemberList
                                  select new Option {
                                      Key = o.wUsrRID.ToString(),
                                      Title = o.wCName
                                  }).ToList();
                        _opLst.Insert(0, new Option() { Key = "1", Title = Lang.txtNoFollower });
                        _opLst.Insert(0, new Option() { Key = "", Title = Lang.All });

                    } else {
                        _opLst.Insert(0, new Option() { Key = "1", Title = Lang.txtNoFollower });
                        _opLst.Insert(0, new Option() { Key = "", Title = Lang.All });
                        if (__AllTeamMemberList != null) {
                            __AllTeamMemberList.Clear();
                        }
                    }



                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);

            }

            return _opLst;

        }



        #endregion

        private void ClearData() {
            // reset UI
            SelectedCreditControl = null;
            VisAgentListUnHiden = Visibility.Visible;
            VisAgentListHiden = Visibility.Collapsed;
            HideColumns = "3,4,5,6,7";
            WrapPanelWidth = "60";
            CreditControlLst = new List<Option>(HorizontalDatalLst);

            // clear Data
            if (ComingDataAgent != null)
                ComingDataAgent.Clear();

            if (ExpireDataAgent != null)
                ExpireDataAgent.Clear();

            if (AppointmentExpireDataAgent != null)
                AppointmentExpireDataAgent.Clear();

            if (FollowDataAgent != null)
                FollowDataAgent.Clear();

            if (SolutionExpireDataAgent != null)
                SolutionExpireDataAgent.Clear();

            if (AllDataAgent != null)
                AllDataAgent.Clear();

            UcCreditControlDtlVM.ClearData();
        }


        public class MarkerSum {
            public string wCredit { get; set; }
            public string wExpire { get; set; }
            public string wOutStanding { get; set; }
        }
    }
}
