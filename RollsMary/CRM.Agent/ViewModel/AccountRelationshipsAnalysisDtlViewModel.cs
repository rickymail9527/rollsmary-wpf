using CRM.Agent.AgentService;
using CRM.Agent.Service;
using CRM.Share.Global.OptionLst;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace CRM.Agent.ViewModel {
    public class AccountRelationshipsAnalysisDtlViewModel : ViewModelBase {

        // temporary hard coded as List page not impleemnetd yet and will remove.
        private string __agentCodeIn;
        private DateTime __todayDateTime = new DateTime(2011, 10, 1);//DateTime.Now;

        private IAgentRepository __agentRepository;
        private List<Option> __downlineSettingsContactLst;

        //Cleanup Action
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AccountRelationshipsAnalysisDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        public List<Option> DownlineSettingsContactLst {
            get { return this.__downlineSettingsContactLst; }
            set {
                Set(() => DownlineSettingsContactLst, ref __downlineSettingsContactLst, value);
                RaisePropertyChanged("DownlineSettingsContactLst");
            }
        }

        private List<Option> __downlineSettingsGeneralLst;
        public List<Option> DownlineSettingsGeneralLst {
            get { return this.__downlineSettingsGeneralLst; }
            set {
                Set(() => DownlineSettingsGeneralLst, ref __downlineSettingsGeneralLst, value);
                RaisePropertyChanged("DownlineSettingsGeneralLst");
            }
        }

        private List<Option> __downlineSettingsExpensesLst;
        public List<Option> DownlineSettingsExpensesLst {
            get { return this.__downlineSettingsExpensesLst; }
            set {
                Set(() => DownlineSettingsExpensesLst, ref __downlineSettingsExpensesLst, value);
                RaisePropertyChanged("DownlineSettingsExpensesLst");
            }
        }

        private List<Option> __downlineSettingsReminderLst;
        public List<Option> DownlineSettingsReminderLst {
            get { return this.__downlineSettingsReminderLst; }
            set {
                Set(() => DownlineSettingsReminderLst, ref __downlineSettingsReminderLst, value);
                RaisePropertyChanged("DownlineSettingsReminderLst");
            }
        }

        private GetDownlineSettingsResult __defaultValueForDownliner;
        public GetDownlineSettingsResult DefaultValueForDownliner {
            get { return __defaultValueForDownliner; }
            set {
                Set(() => DefaultValueForDownliner, ref __defaultValueForDownliner, value);
                RaisePropertyChanged("DefaultValueForDownliner ");
            }
        }

        private GetDownlineSettingsResult __defaultValueFromUpliners;
        public GetDownlineSettingsResult DefaultValueFromUpliners {
            get { return __defaultValueFromUpliners; }
            set {
                Set(() => DefaultValueFromUpliners, ref __defaultValueFromUpliners, value);
                RaisePropertyChanged("DefaultValueFromUpliners ");
            }
        }

        private List<Option> __accountStatusLst;
        public List<Option> AccountStatusLst {
            get { return this.__accountStatusLst; }
            set {
                Set(() => AccountStatusLst, ref __accountStatusLst, value);
                RaisePropertyChanged("AccountStatusLst");
            }
        }

        private List<Option> __accountSubStatusLst;
        public List<Option> AccountSubStatusLst {
            get { return this.__accountSubStatusLst; }
            set {
                Set(() => AccountSubStatusLst, ref __accountSubStatusLst, value);
                RaisePropertyChanged("AccountSubStatusLst");
            }
        }

        private List<Option> __downlineSettingsTypeLst;
        public List<Option> DownlineSettingsTypeLst {
            get { return this.__downlineSettingsTypeLst; }
            set {
                Set(() => DownlineSettingsTypeLst, ref __downlineSettingsTypeLst, value);
                RaisePropertyChanged("DownlineSettingsTypeLst");
            }
        }

        private string __isMeetingReminder;
        public string IsMeetingReminder {
            get { return this.__isMeetingReminder; }
            set {
                Set(() => IsMeetingReminder, ref __isMeetingReminder, value);
                RaisePropertyChanged("IsMeetingReminder");
            }
        }

        private string __isEventReminder;
        public string IsEventReminder {
            get { return this.__isEventReminder; }
            set {
                Set(() => IsEventReminder, ref __isEventReminder, value);
                RaisePropertyChanged("IsEventReminder");
            }
        }

        private string __isGiftReminder;
        public string IsGiftReminder {
            get { return this.__isGiftReminder; }
            set {
                Set(() => IsGiftReminder, ref __isGiftReminder, value);
                RaisePropertyChanged("IsGiftReminder");
            }
        }

        private string __isInvitationReminder;
        public string IsInvitationReminder {
            get { return this.__isInvitationReminder; }
            set {
                Set(() => IsInvitationReminder, ref __isInvitationReminder, value);
                RaisePropertyChanged("IsInvitationReminder");
            }
        }

        private string __isBirthdayReminder;
        public string IsBirthdayReminder {
            get { return this.__isBirthdayReminder; }
            set {
                Set(() => IsBirthdayReminder, ref __isBirthdayReminder, value);
                RaisePropertyChanged("IsBirthdayReminder");
            }
        }

        private string __isProvideRepaymentStatus;
        public string IsProvideRepaymentStatus {
            get { return this.__isProvideRepaymentStatus; }
            set {
                Set(() => IsProvideRepaymentStatus, ref __isProvideRepaymentStatus, value);
                RaisePropertyChanged("IsProvideRepaymentStatus");
            }
        }

        private string __birthdayMealPresentArrangement;
        public string BirthdayMealPresentArrangement {
            get { return this.__birthdayMealPresentArrangement; }
            set {
                Set(() => BirthdayMealPresentArrangement, ref __birthdayMealPresentArrangement, value);
                RaisePropertyChanged("BirthdayMealPresentArrangement");
                BirthdayMealPresentArrangement_ET = BirthdayMealPresentArrangement.Contains("ET") ? true : false;
                BirthdayMealPresentArrangement_Owner = BirthdayMealPresentArrangement.Contains("OWNER") ? true : false;
                BirthdayMealPresentArrangement_Agent = BirthdayMealPresentArrangement.Contains("AGENT") ? true : false;
                BirthdayMealPresentArrangement_No = BirthdayMealPresentArrangement.Contains("NO") ? true : false;
            }
        }

        private bool __birthdayMealPresentArrangement_ET;
        public bool BirthdayMealPresentArrangement_ET {
            get { return this.__birthdayMealPresentArrangement_ET; }
            set {
                Set(() => BirthdayMealPresentArrangement_ET, ref __birthdayMealPresentArrangement_ET, value);
                if (BirthdayMealPresentArrangement_ET) {
                    BirthdayMealPresentArrangement_No = false;
                }
            }
        }

        private bool __birthdayMealPresentArrangement_Owner;
        public bool BirthdayMealPresentArrangement_Owner {
            get { return this.__birthdayMealPresentArrangement_Owner; }
            set {
                Set(() => BirthdayMealPresentArrangement_Owner, ref __birthdayMealPresentArrangement_Owner, value);
                if (BirthdayMealPresentArrangement_Owner) {
                    BirthdayMealPresentArrangement_No = false;
                }
            }
        }

        private bool __birthdayMealPresentArrangement_Agent;
        public bool BirthdayMealPresentArrangement_Agent {
            get { return this.__birthdayMealPresentArrangement_Agent; }
            set {
                Set(() => BirthdayMealPresentArrangement_Agent, ref __birthdayMealPresentArrangement_Agent, value);
                if (BirthdayMealPresentArrangement_Agent) {
                    BirthdayMealPresentArrangement_No = false;
                }
            }
        }

        private bool __birthdayMealPresentArrangement_No;
        public bool BirthdayMealPresentArrangement_No {
            get { return this.__birthdayMealPresentArrangement_No; }
            set {
                Set(() => BirthdayMealPresentArrangement_No, ref __birthdayMealPresentArrangement_No, value);
                if (BirthdayMealPresentArrangement_No) {
                    BirthdayMealPresentArrangement_ET = BirthdayMealPresentArrangement_Owner = BirthdayMealPresentArrangement_Agent = false;
                }
            }
        }

        private string __targetAchievedGift;
        public string TargetAchievedGift {
            get { return this.__targetAchievedGift; }
            set {
                Set(() => TargetAchievedGift, ref __targetAchievedGift, value);
                RaisePropertyChanged("TargetAchievedGift");
                TargetAchievedGift_ET = TargetAchievedGift.Contains("ET") ? true : false;
                TargetAchievedGift_Owner = TargetAchievedGift.Contains("OWNER") ? true : false;
                TargetAchievedGift_Agent = TargetAchievedGift.Contains("AGENT") ? true : false;
                TargetAchievedGift_No = TargetAchievedGift.Contains("NO") ? true : false;
            }
        }

        private bool __targetAchievedGift_ET;
        public bool TargetAchievedGift_ET {
            get { return this.__targetAchievedGift_ET; }
            set {
                Set(() => TargetAchievedGift_ET, ref __targetAchievedGift_ET, value);
                if (TargetAchievedGift_ET) {
                    TargetAchievedGift_No = false;
                }
            }
        }

        private bool __targetAchievedGift_Owner;
        public bool TargetAchievedGift_Owner {
            get { return this.__targetAchievedGift_Owner; }
            set {
                Set(() => TargetAchievedGift_Owner, ref __targetAchievedGift_Owner, value);
                if (TargetAchievedGift_Owner) {
                    TargetAchievedGift_No = false;
                }
            }
        }

        private bool __targetAchievedGift_Agent;
        public bool TargetAchievedGift_Agent {
            get { return this.__targetAchievedGift_Agent; }
            set {
                Set(() => TargetAchievedGift_Agent, ref __targetAchievedGift_Agent, value);
                if (TargetAchievedGift_Agent) {
                    TargetAchievedGift_No = false;
                }
            }
        }

        private bool __targetAchievedGift_No;
        public bool TargetAchievedGift_No {
            get { return this.__targetAchievedGift_No; }
            set {
                Set(() => TargetAchievedGift_No, ref __targetAchievedGift_No, value);
                if (TargetAchievedGift_No) {
                    TargetAchievedGift_ET = TargetAchievedGift_Owner = TargetAchievedGift_Agent = false;
                }
            }
        }


        private string __eventInvitation;
        public string EventInvitation {
            get { return this.__eventInvitation; }
            set {
                Set(() => EventInvitation, ref __eventInvitation, value);
                RaisePropertyChanged("EventInvitation");
                EventInvitation_ET = EventInvitation.Contains("ET") ? true : false;
                EventInvitation_Owner = EventInvitation.Contains("OWNER") ? true : false;
                EventInvitation_Agent = EventInvitation.Contains("AGENT") ? true : false;
                EventInvitation_No = EventInvitation.Contains("NO") ? true : false;
            }
        }

        private bool __eventInvitation_ET;
        public bool EventInvitation_ET {
            get { return this.__eventInvitation_ET; }
            set {
                Set(() => EventInvitation_ET, ref __eventInvitation_ET, value);
                if (EventInvitation_ET) {
                    EventInvitation_No = false;
                }
            }
        }

        private bool __eventInvitation_Owner;
        public bool EventInvitation_Owner {
            get { return this.__eventInvitation_Owner; }
            set {
                Set(() => EventInvitation_Owner, ref __eventInvitation_Owner, value);
                if (EventInvitation_Owner) {
                    EventInvitation_No = false;
                }
            }
        }

        private bool __eventInvitation_Agent;
        public bool EventInvitation_Agent {
            get { return this.__eventInvitation_Agent; }
            set {
                Set(() => EventInvitation_Agent, ref __eventInvitation_Agent, value);
                if (EventInvitation_Agent) {
                    EventInvitation_No = false;
                }
            }
        }

        private bool __eventInvitation_No;
        public bool EventInvitation_No {
            get { return this.__eventInvitation_No; }
            set {
                Set(() => EventInvitation_No, ref __eventInvitation_No, value);
                if (EventInvitation_No) {
                    EventInvitation_ET = EventInvitation_Owner = EventInvitation_Agent = false;
                }
            }
        }

        private string __waytoRemind;
        public string WaytoRemind {
            get { return this.__waytoRemind; }
            set {
                Set(() => WaytoRemind, ref __waytoRemind, value);
                RaisePropertyChanged("WaytoRemind");
            }
        }

        private string __isResponsibleForExpenses;
        public string IsResponsibleForExpenses {
            get { return this.__isResponsibleForExpenses; }
            set {
                Set(() => IsResponsibleForExpenses, ref __isResponsibleForExpenses, value);
                RaisePropertyChanged("IsResponsibleForExpenses");
            }
        }


        private string __isContactInBarrierLanRegion;
        public string IsContactInBarrierLanRegion {
            get { return this.__isContactInBarrierLanRegion; }
            set {
                Set(() => IsContactInBarrierLanRegion, ref __isContactInBarrierLanRegion, value);
                RaisePropertyChanged("IsContactInBarrierLanRegion");
            }
        }


        private string __isNotContactInWorld;
        public string IsNotContactInWorld {
            get { return this.__isNotContactInWorld; }
            set {
                Set(() => IsNotContactInWorld, ref __isNotContactInWorld, value);
                RaisePropertyChanged("IsNotContactInWorld");
            }
        }

        //Upliners:
        private string __isMeetingReminderUpliner;
        public string IsMeetingReminderUpliner {
            get { return this.__isMeetingReminderUpliner; }
            set {
                Set(() => IsMeetingReminderUpliner, ref __isMeetingReminderUpliner, value);
                RaisePropertyChanged("IsMeetingReminderUpliner");
            }
        }

        private string __isEventReminderUpliner;
        public string IsEventReminderUpliner {
            get { return this.__isEventReminderUpliner; }
            set {
                Set(() => IsEventReminderUpliner, ref __isEventReminderUpliner, value);
                RaisePropertyChanged("IsEventReminderUpliner");
            }
        }

        private string __isGiftReminderUpliner;
        public string IsGiftReminderUpliner {
            get { return this.__isGiftReminderUpliner; }
            set {
                Set(() => IsGiftReminderUpliner, ref __isGiftReminderUpliner, value);
                RaisePropertyChanged("IsGiftReminderUpliner");
            }
        }

        private string __isInvitationReminderUpliner;
        public string IsInvitationReminderUpliner {
            get { return this.__isInvitationReminderUpliner; }
            set {
                Set(() => IsInvitationReminderUpliner, ref __isInvitationReminderUpliner, value);
                RaisePropertyChanged("IsInvitationReminderUpliner");
            }
        }

        private string __isBirthdayReminderUpliner;
        public string IsBirthdayReminderUpliner {
            get { return this.__isBirthdayReminderUpliner; }
            set {
                Set(() => IsBirthdayReminderUpliner, ref __isBirthdayReminderUpliner, value);
                RaisePropertyChanged("IsBirthdayReminderUpliner");
            }
        }

        private string __isProvideRepaymentStatusUpliner;
        public string IsProvideRepaymentStatusUpliner {
            get { return this.__isProvideRepaymentStatusUpliner; }
            set {
                Set(() => IsProvideRepaymentStatusUpliner, ref __isProvideRepaymentStatusUpliner, value);
                RaisePropertyChanged("IsProvideRepaymentStatusUpliner");
            }
        }

        private string __birthdayMealPresentArrangementUpliner;
        public string BirthdayMealPresentArrangementUpliner {
            get { return this.__birthdayMealPresentArrangementUpliner; }
            set {
                Set(() => BirthdayMealPresentArrangementUpliner, ref __birthdayMealPresentArrangementUpliner, value);
                RaisePropertyChanged("BirthdayMealPresentArrangementUpliner");
                BirthdayMealPresentArrangementUpliner_ET = BirthdayMealPresentArrangementUpliner.Contains("ET") ? true : false;
                BirthdayMealPresentArrangementUpliner_Owner = BirthdayMealPresentArrangementUpliner.Contains("OWNER") ? true : false;
                BirthdayMealPresentArrangementUpliner_Agent = BirthdayMealPresentArrangementUpliner.Contains("AGENT") ? true : false;
                BirthdayMealPresentArrangementUpliner_No = BirthdayMealPresentArrangementUpliner.Contains("NO") ? true : false;
            }
        }

        private bool __birthdayMealPresentArrangementUpliner_ET;
        public bool BirthdayMealPresentArrangementUpliner_ET {
            get { return this.__birthdayMealPresentArrangementUpliner_ET; }
            set {
                Set(() => BirthdayMealPresentArrangementUpliner_ET, ref __birthdayMealPresentArrangementUpliner_ET, value);
                if (BirthdayMealPresentArrangementUpliner_ET) {
                    BirthdayMealPresentArrangementUpliner_No = false;
                }
            }
        }

        private bool __birthdayMealPresentArrangementUpliner_Owner;
        public bool BirthdayMealPresentArrangementUpliner_Owner {
            get { return this.__birthdayMealPresentArrangementUpliner_Owner; }
            set {
                Set(() => BirthdayMealPresentArrangementUpliner_Owner, ref __birthdayMealPresentArrangementUpliner_Owner, value);
                if (BirthdayMealPresentArrangementUpliner_Owner) {
                    BirthdayMealPresentArrangementUpliner_No = false;
                }
            }
        }

        private bool __birthdayMealPresentArrangementUpliner_Agent;
        public bool BirthdayMealPresentArrangementUpliner_Agent {
            get { return this.__birthdayMealPresentArrangementUpliner_Agent; }
            set {
                Set(() => BirthdayMealPresentArrangementUpliner_Agent, ref __birthdayMealPresentArrangementUpliner_Agent, value);
                if (BirthdayMealPresentArrangementUpliner_Agent) {
                    BirthdayMealPresentArrangementUpliner_No = false;
                }
            }
        }

        private bool __birthdayMealPresentArrangementUpliner_No;
        public bool BirthdayMealPresentArrangementUpliner_No {
            get { return this.__birthdayMealPresentArrangementUpliner_No; }
            set {
                Set(() => BirthdayMealPresentArrangementUpliner_No, ref __birthdayMealPresentArrangementUpliner_No, value);
                if (BirthdayMealPresentArrangementUpliner_No) {
                    BirthdayMealPresentArrangementUpliner_ET = BirthdayMealPresentArrangementUpliner_Owner = BirthdayMealPresentArrangementUpliner_Agent = false;
                }
            }
        }

        private string __targetAchievedGiftUpliner;
        public string TargetAchievedGiftUpliner {
            get { return this.__targetAchievedGiftUpliner; }
            set {
                Set(() => TargetAchievedGiftUpliner, ref __targetAchievedGiftUpliner, value);
                RaisePropertyChanged("TargetAchievedGiftUpliner");
                TargetAchievedGiftUpliner_ET = TargetAchievedGiftUpliner.Contains("ET") ? true : false;
                TargetAchievedGiftUpliner_Owner = TargetAchievedGiftUpliner.Contains("OWNER") ? true : false;
                TargetAchievedGiftUpliner_Agent = TargetAchievedGiftUpliner.Contains("AGENT") ? true : false;
                TargetAchievedGiftUpliner_No = TargetAchievedGiftUpliner.Contains("NO") ? true : false;
            }
        }

        private bool __targetAchievedGiftUpliner_ET;
        public bool TargetAchievedGiftUpliner_ET {
            get { return this.__targetAchievedGiftUpliner_ET; }
            set {
                Set(() => TargetAchievedGiftUpliner_ET, ref __targetAchievedGiftUpliner_ET, value);
                if (TargetAchievedGiftUpliner_ET) {
                    TargetAchievedGiftUpliner_No = false;
                }
            }
        }

        private bool __targetAchievedGiftUpliner_Owner;
        public bool TargetAchievedGiftUpliner_Owner {
            get { return this.__targetAchievedGiftUpliner_Owner; }
            set {
                Set(() => TargetAchievedGiftUpliner_Owner, ref __targetAchievedGiftUpliner_Owner, value);
                if (TargetAchievedGiftUpliner_Owner) {
                    TargetAchievedGiftUpliner_No = false;
                }
            }
        }

        private bool __targetAchievedGiftUpliner_Agent;
        public bool TargetAchievedGiftUpliner_Agent {
            get { return this.__targetAchievedGiftUpliner_Agent; }
            set {
                Set(() => TargetAchievedGiftUpliner_Agent, ref __targetAchievedGiftUpliner_Agent, value);
                if (TargetAchievedGiftUpliner_Agent) {
                    TargetAchievedGiftUpliner_No = false;
                }
            }
        }

        private bool __targetAchievedGiftUpliner_No;
        public bool TargetAchievedGiftUpliner_No {
            get { return this.__targetAchievedGiftUpliner_No; }
            set {
                Set(() => TargetAchievedGiftUpliner_No, ref __targetAchievedGiftUpliner_No, value);
                if (TargetAchievedGiftUpliner_No) {
                    TargetAchievedGiftUpliner_ET = TargetAchievedGiftUpliner_Owner = TargetAchievedGiftUpliner_Agent = false;
                }
            }
        }

        private string __eventInvitationUpliner;
        public string EventInvitationUpliner {
            get { return this.__eventInvitationUpliner; }
            set {
                Set(() => EventInvitationUpliner, ref __eventInvitationUpliner, value);
                RaisePropertyChanged("EventInvitationUpliner");
                EventInvitationUpliner_ET = EventInvitationUpliner.Contains("ET") ? true : false;
                EventInvitationUpliner_Owner = EventInvitationUpliner.Contains("OWNER") ? true : false;
                EventInvitationUpliner_Agent = EventInvitationUpliner.Contains("AGENT") ? true : false;
                EventInvitationUpliner_No = EventInvitationUpliner.Contains("NO") ? true : false;
            }
        }

        private bool __eventInvitationUpliner_ET;
        public bool EventInvitationUpliner_ET {
            get { return this.__eventInvitationUpliner_ET; }
            set {
                Set(() => EventInvitationUpliner_ET, ref __eventInvitationUpliner_ET, value);
                if (EventInvitationUpliner_ET) {
                    EventInvitationUpliner_No = false;
                }
            }
        }

        private bool __eventInvitationUpliner_Owner;
        public bool EventInvitationUpliner_Owner {
            get { return this.__eventInvitationUpliner_Owner; }
            set {
                Set(() => EventInvitationUpliner_Owner, ref __eventInvitationUpliner_Owner, value);
                if (EventInvitationUpliner_Owner) {
                    EventInvitationUpliner_No = false;
                }
            }
        }

        private bool __eventInvitationUpliner_Agent;
        public bool EventInvitationUpliner_Agent {
            get { return this.__eventInvitationUpliner_Agent; }
            set {
                Set(() => EventInvitationUpliner_Agent, ref __eventInvitationUpliner_Agent, value);
                if (EventInvitationUpliner_Agent) {
                    EventInvitationUpliner_No = false;
                }
            }
        }

        private bool __eventInvitationUpliner_No;
        public bool EventInvitationUpliner_No {
            get { return this.__eventInvitationUpliner_No; }
            set {
                Set(() => EventInvitationUpliner_No, ref __eventInvitationUpliner_No, value);
                if (EventInvitationUpliner_No) {
                    EventInvitationUpliner_ET = EventInvitationUpliner_Owner = EventInvitationUpliner_Agent = false;
                }
            }
        }

        private string __waytoRemindUpliner;
        public string WaytoRemindUpliner {
            get { return this.__waytoRemindUpliner; }
            set {
                Set(() => WaytoRemindUpliner, ref __waytoRemindUpliner, value);
                RaisePropertyChanged("WaytoRemindUpliner");
            }
        }

        private string __isResponsibleForExpensesUpliner;
        public string IsResponsibleForExpensesUpliner {
            get { return this.__isResponsibleForExpensesUpliner; }
            set {
                Set(() => IsResponsibleForExpensesUpliner, ref __isResponsibleForExpensesUpliner, value);
                RaisePropertyChanged("IsResponsibleForExpensesUpliner");
            }
        }


        private string __downlineSettingsType;
        public string DownlineSettingsType {
            get { return this.__downlineSettingsType; }
            set {
                Set(() => DownlineSettingsType, ref __downlineSettingsType, value);
                EnableDisableFieldsFromUpliners();
                RaisePropertyChanged("DownlineSettingsType");
            }
        }

        private string __accountStatus;
        public string AccountStatus {
            get { return this.__accountStatus; }
            set {
                Set(() => AccountStatus, ref __accountStatus, value);
                RaisePropertyChanged("AccountStatus");
            }
        }

        private string __accountSubStatus;
        public string AccountSubStatus {
            get { return this.__accountSubStatus; }
            set {
                Set(() => AccountSubStatus, ref __accountSubStatus, value);
                RaisePropertyChanged("AccountSubStatus");
            }
        }

        private GetAccountAnalysisResult __accountAnalysisData;
        public GetAccountAnalysisResult AccountAnalysisData {
            get { return __accountAnalysisData; }
            set { Set(() => AccountAnalysisData, ref __accountAnalysisData, value); }
        }

        private GetAccountAnalysisAgentInfoResult __accountAnalysisAgentInfoData;
        public GetAccountAnalysisAgentInfoResult AccountAnalysisAgentInfoData {
            get { return __accountAnalysisAgentInfoData; }
            set { Set(() => AccountAnalysisAgentInfoData, ref __accountAnalysisAgentInfoData, value); }
        }

        private bool __isEnableMeetingReminderDownliner = false;
        public bool IsEnableMeetingReminderDownliner {
            get { return this.__isEnableMeetingReminderDownliner; }
            set {
                Set(() => IsEnableMeetingReminderDownliner, ref __isEnableMeetingReminderDownliner, value);
                RaisePropertyChanged("IsEnableMeetingReminderDownliner");
            }
        }

        private bool __isEnableEventReminderDownliner = false;
        public bool IsEnableEventReminderDownliner {
            get { return this.__isEnableEventReminderDownliner; }
            set {
                Set(() => IsEnableEventReminderDownliner, ref __isEnableEventReminderDownliner, value);
                RaisePropertyChanged("IsEnableEventReminderDownliner");
            }
        }

        private bool __isEnableGiftReminderDownliner = false;
        public bool IsEnableGiftReminderDownliner {
            get { return this.__isEnableGiftReminderDownliner; }
            set {
                Set(() => IsEnableGiftReminderDownliner, ref __isEnableGiftReminderDownliner, value);
                RaisePropertyChanged("IsEnableGiftReminderDownliner");
            }
        }

        private bool __isEnableGiftRemarks = false;
        public bool IsEnableGiftRemarks {
            get { return this.__isEnableGiftRemarks; }
            set {
                Set(() => IsEnableGiftRemarks, ref __isEnableGiftRemarks, value);
                RaisePropertyChanged("IsEnableGiftRemarks");
            }
        }

        private bool __isEnableInvitationReminderDownliner = false;
        public bool IsEnableInvitationReminderDownliner {
            get { return this.__isEnableInvitationReminderDownliner; }
            set {
                Set(() => IsEnableInvitationReminderDownliner, ref __isEnableInvitationReminderDownliner, value);
                RaisePropertyChanged("IsEnableInvitationReminderDownliner");
            }
        }

        private bool __isEnableDownlinerBirthdayReminder = false;
        public bool IsEnableDownlinerBirthdayReminder {
            get { return this.__isEnableDownlinerBirthdayReminder; }
            set {
                Set(() => IsEnableDownlinerBirthdayReminder, ref __isEnableDownlinerBirthdayReminder, value);
                RaisePropertyChanged("IsEnableDownlinerBirthdayReminder");
            }
        }

        private bool __isEnableProvideDownlinerRepaymentStatus = false;
        public bool IsEnableProvideDownlinerRepaymentStatus {
            get { return this.__isEnableProvideDownlinerRepaymentStatus; }
            set {
                Set(() => IsEnableProvideDownlinerRepaymentStatus, ref __isEnableProvideDownlinerRepaymentStatus, value);
                RaisePropertyChanged("IsEnableProvideDownlinerRepaymentStatus");
            }
        }

        private bool __isEnableBirthdayMealPresentArrangement = false;
        public bool IsEnableBirthdayMealPresentArrangement {
            get { return this.__isEnableBirthdayMealPresentArrangement; }
            set {
                Set(() => IsEnableBirthdayMealPresentArrangement, ref __isEnableBirthdayMealPresentArrangement, value);
                RaisePropertyChanged("IsEnableBirthdayMealPresentArrangement");
            }
        }

        private bool __isEnableTargetAchievedGift = false;
        public bool IsEnableTargetAchievedGift {
            get { return this.__isEnableTargetAchievedGift; }
            set {
                Set(() => IsEnableTargetAchievedGift, ref __isEnableTargetAchievedGift, value);
                RaisePropertyChanged("IsEnableTargetAchievedGift");
            }
        }

        private bool __isEnableEventInvitation = false;
        public bool IsEnableEventInvitation {
            get { return this.__isEnableEventInvitation; }
            set {
                Set(() => IsEnableEventInvitation, ref __isEnableEventInvitation, value);
                RaisePropertyChanged("IsEnableEventInvitation");
            }
        }

        private bool __isEnableWayToRemind = false;
        public bool IsEnableWayToRemind {
            get { return this.__isEnableWayToRemind; }
            set {
                Set(() => IsEnableWayToRemind, ref __isEnableWayToRemind, value);
                RaisePropertyChanged("IsEnableWayToRemind");
            }
        }

        private bool __isEnableWayToRemindRemarks = false;
        public bool IsEnableWayToRemindRemarks {
            get { return this.__isEnableWayToRemindRemarks; }
            set {
                Set(() => IsEnableWayToRemindRemarks, ref __isEnableWayToRemindRemarks, value);
                RaisePropertyChanged("IsEnableWayToRemindRemarks");
            }
        }

        private bool __isEnableResponsibleExpensesDownliner = false;
        public bool IsEnableResponsibleExpensesDownliner {
            get { return this.__isEnableResponsibleExpensesDownliner; }
            set {
                Set(() => IsEnableResponsibleExpensesDownliner, ref __isEnableResponsibleExpensesDownliner, value);
                RaisePropertyChanged("IsEnableResponsibleExpensesDownliner");
            }
        }

        private decimal __wThisMonthsARolling;
        public decimal wThisMonthsARolling {
            get { return this.__wThisMonthsARolling; }
            set {
                Set(() => wThisMonthsARolling, ref __wThisMonthsARolling, value);
                RaisePropertyChanged("wThisMonthsARolling");
            }
        }

        private decimal __wThisMonthsBRolling;
        public decimal wThisMonthsBRolling {
            get { return this.__wThisMonthsBRolling; }
            set {
                Set(() => wThisMonthsBRolling, ref __wThisMonthsBRolling, value);
                RaisePropertyChanged("wThisMonthsBRolling");
            }
        }

        private decimal __wThisMonthsABRolling;
        public decimal wThisMonthsABRolling {
            get { return this.__wThisMonthsABRolling; }
            set {
                Set(() => wThisMonthsABRolling, ref __wThisMonthsABRolling, value);
                RaisePropertyChanged("wThisMonthsABRolling");
            }
        }

        private decimal __wThisMonthsARollingWithDownliner;
        public decimal wThisMonthsARollingWithDownliner {
            get { return this.__wThisMonthsARollingWithDownliner; }
            set {
                Set(() => wThisMonthsARollingWithDownliner, ref __wThisMonthsARollingWithDownliner, value);
                RaisePropertyChanged("wThisMonthsARollingWithDownliner");
            }
        }

        private decimal __wThisMonthsBRollingWithDownliner;
        public decimal wThisMonthsBRollingWithDownliner {
            get { return this.__wThisMonthsBRollingWithDownliner; }
            set {
                Set(() => wThisMonthsBRollingWithDownliner, ref __wThisMonthsBRollingWithDownliner, value);
                RaisePropertyChanged("wThisMonthsBRollingWithDownliner");
            }
        }

        private decimal __wThisMonthsABRollingWithDownliner;
        public decimal wThisMonthsABRollingWithDownliner {
            get { return this.__wThisMonthsABRollingWithDownliner; }
            set {
                Set(() => wThisMonthsABRollingWithDownliner, ref __wThisMonthsABRollingWithDownliner, value);
                RaisePropertyChanged("wThisMonthsABRollingWithDownliner");
            }
        }

        private decimal __wLastMonthsARolling;
        public decimal wLastMonthsARolling {
            get { return this.__wLastMonthsARolling; }
            set {
                Set(() => wLastMonthsARolling, ref __wLastMonthsARolling, value);
                RaisePropertyChanged("wLastMonthsARolling");
            }
        }

        private decimal __wLastMonthsBRolling;
        public decimal wLastMonthsBRolling {
            get { return this.__wLastMonthsBRolling; }
            set {
                Set(() => wLastMonthsBRolling, ref __wLastMonthsBRolling, value);
                RaisePropertyChanged("wLastMonthsBRolling");
            }
        }

        private decimal __wLastMonthsABRolling;
        public decimal wLastMonthsABRolling {
            get { return this.__wLastMonthsABRolling; }
            set {
                Set(() => wLastMonthsABRolling, ref __wLastMonthsABRolling, value);
                RaisePropertyChanged("wLastMonthsABRolling");
            }
        }

        private decimal __wLastMonthsARollingWithDownliner;
        public decimal wLastMonthsARollingWithDownliner {
            get { return this.__wLastMonthsARollingWithDownliner; }
            set {
                Set(() => wLastMonthsARollingWithDownliner, ref __wLastMonthsARollingWithDownliner, value);
                RaisePropertyChanged("wLastMonthsARollingWithDownliner");
            }
        }

        private decimal __wLastMonthsBRollingWithDownliner;
        public decimal wLastMonthsBRollingWithDownliner {
            get { return this.__wLastMonthsBRollingWithDownliner; }
            set {
                Set(() => wLastMonthsBRollingWithDownliner, ref __wLastMonthsBRollingWithDownliner, value);
                RaisePropertyChanged("wLastMonthsBRollingWithDownliner");
            }
        }

        private decimal __wLastMonthsABRollingWithDownliner;
        public decimal wLastMonthsABRollingWithDownliner {
            get { return this.__wLastMonthsABRollingWithDownliner; }
            set {
                Set(() => wLastMonthsABRollingWithDownliner, ref __wLastMonthsABRollingWithDownliner, value);
                RaisePropertyChanged("wLastMonthsABRollingWithDownliner");
            }
        }

        private decimal __wLast2MonthsARolling;
        public decimal wLast2MonthsARolling {
            get { return this.__wLast2MonthsARolling; }
            set {
                Set(() => wLast2MonthsARolling, ref __wLast2MonthsARolling, value);
                RaisePropertyChanged("wLast2MonthsARolling");
            }
        }

        private decimal __wLast2MonthsBRolling;
        public decimal wLast2MonthsBRolling {
            get { return this.__wLast2MonthsBRolling; }
            set {
                Set(() => wLast2MonthsBRolling, ref __wLast2MonthsBRolling, value);
                RaisePropertyChanged("wLast2MonthsBRolling");
            }
        }

        private decimal __wLast2MonthsABRolling;
        public decimal wLast2MonthsABRolling {
            get { return this.__wLast2MonthsABRolling; }
            set {
                Set(() => wLast2MonthsABRolling, ref __wLast2MonthsABRolling, value);
                RaisePropertyChanged("wLast2MonthsABRolling");
            }
        }

        private decimal __wLast2MonthsARollingWithDownliner;
        public decimal wLast2MonthsARollingWithDownliner {
            get { return this.__wLast2MonthsARollingWithDownliner; }
            set {
                Set(() => wLast2MonthsARollingWithDownliner, ref __wLast2MonthsARollingWithDownliner, value);
                RaisePropertyChanged("wLast2MonthsARollingWithDownliner");
            }
        }

        private decimal __wLast2MonthsBRollingWithDownliner;
        public decimal wLast2MonthsBRollingWithDownliner {
            get { return this.__wLast2MonthsBRollingWithDownliner; }
            set {
                Set(() => wLast2MonthsBRollingWithDownliner, ref __wLast2MonthsBRollingWithDownliner, value);
                RaisePropertyChanged("wLast2MonthsBRollingWithDownliner");
            }
        }

        private decimal __wLast2MonthsABRollingWithDownliner;
        public decimal wLast2MonthsABRollingWithDownliner {
            get { return this.__wLast2MonthsABRollingWithDownliner; }
            set {
                Set(() => wLast2MonthsABRollingWithDownliner, ref __wLast2MonthsABRollingWithDownliner, value);
                RaisePropertyChanged("wLast2MonthsABRollingWithDownliner");
            }
        }

        private decimal __wLast3MonthsARolling;
        public decimal wLast3MonthsARolling {
            get { return this.__wLast3MonthsARolling; }
            set {
                Set(() => wLast3MonthsARolling, ref __wLast3MonthsARolling, value);
                RaisePropertyChanged("wLast3MonthsARolling");
            }
        }

        private decimal __wLast3MonthsBRolling;
        public decimal wLast3MonthsBRolling {
            get { return this.__wLast3MonthsBRolling; }
            set {
                Set(() => wLast3MonthsBRolling, ref __wLast3MonthsBRolling, value);
                RaisePropertyChanged("wLast3MonthsBRolling");
            }
        }

        private decimal __wLast3MonthsABRolling;
        public decimal wLast3MonthsABRolling {
            get { return this.__wLast3MonthsABRolling; }
            set {
                Set(() => wLast3MonthsABRolling, ref __wLast3MonthsABRolling, value);
                RaisePropertyChanged("wLast3MonthsABRolling");
            }
        }

        private decimal __wLast3MonthsARollingWithDownliner;
        public decimal wLast3MonthsARollingWithDownliner {
            get { return this.__wLast3MonthsARollingWithDownliner; }
            set {
                Set(() => wLast3MonthsARollingWithDownliner, ref __wLast3MonthsARollingWithDownliner, value);
                RaisePropertyChanged("wLast3MonthsARollingWithDownliner");
            }
        }

        private decimal __wLast3MonthsBRollingWithDownliner;
        public decimal wLast3MonthsBRollingWithDownliner {
            get { return this.__wLast3MonthsBRollingWithDownliner; }
            set {
                Set(() => wLast3MonthsBRollingWithDownliner, ref __wLast3MonthsBRollingWithDownliner, value);
                RaisePropertyChanged("wLast3MonthsBRollingWithDownliner");
            }
        }

        private decimal __wLast3MonthsABRollingWithDownliner;
        public decimal wLast3MonthsABRollingWithDownliner {
            get { return this.__wLast3MonthsABRollingWithDownliner; }
            set {
                Set(() => wLast3MonthsABRollingWithDownliner, ref __wLast3MonthsABRollingWithDownliner, value);
                RaisePropertyChanged("wLast3MonthsABRollingWithDownliner");
            }
        }

        private decimal __wLast4MonthsARolling;
        public decimal wLast4MonthsARolling {
            get { return this.__wLast4MonthsARolling; }
            set {
                Set(() => wLast4MonthsARolling, ref __wLast4MonthsARolling, value);
                RaisePropertyChanged("wLast4MonthsARolling");
            }
        }

        private decimal __wLast4MonthsBRolling;
        public decimal wLast4MonthsBRolling {
            get { return this.__wLast4MonthsBRolling; }
            set {
                Set(() => wLast4MonthsBRolling, ref __wLast4MonthsBRolling, value);
                RaisePropertyChanged("wLast4MonthsBRolling");
            }
        }

        private decimal __wLast4MonthsABRolling;
        public decimal wLast4MonthsABRolling {
            get { return this.__wLast4MonthsABRolling; }
            set {
                Set(() => wLast4MonthsABRolling, ref __wLast4MonthsABRolling, value);
                RaisePropertyChanged("wLast4MonthsABRolling");
            }
        }

        private decimal __wLast4MonthsARollingWithDownliner;
        public decimal wLast4MonthsARollingWithDownliner {
            get { return this.__wLast4MonthsARollingWithDownliner; }
            set {
                Set(() => wLast4MonthsARollingWithDownliner, ref __wLast4MonthsARollingWithDownliner, value);
                RaisePropertyChanged("wLast4MonthsARollingWithDownliner");
            }
        }

        private decimal __wLast4MonthsBRollingWithDownliner;
        public decimal wLast4MonthsBRollingWithDownliner {
            get { return this.__wLast4MonthsBRollingWithDownliner; }
            set {
                Set(() => wLast4MonthsBRollingWithDownliner, ref __wLast4MonthsBRollingWithDownliner, value);
                RaisePropertyChanged("wLast4MonthsBRollingWithDownliner");
            }
        }

        private decimal __wLast4MonthsABRollingWithDownliner;
        public decimal wLast4MonthsABRollingWithDownliner {
            get { return this.__wLast4MonthsABRollingWithDownliner; }
            set {
                Set(() => wLast4MonthsABRollingWithDownliner, ref __wLast4MonthsABRollingWithDownliner, value);
                RaisePropertyChanged("wLast4MonthsABRollingWithDownliner");
            }
        }

        private decimal __wLast5MonthsARolling;
        public decimal wLast5MonthsARolling {
            get { return this.__wLast5MonthsARolling; }
            set {
                Set(() => wLast5MonthsARolling, ref __wLast5MonthsARolling, value);
                RaisePropertyChanged("wLast5MonthsARolling");
            }
        }

        private decimal __wLast5MonthsBRolling;
        public decimal wLast5MonthsBRolling {
            get { return this.__wLast5MonthsBRolling; }
            set {
                Set(() => wLast5MonthsBRolling, ref __wLast5MonthsBRolling, value);
                RaisePropertyChanged("wLast5MonthsBRolling");
            }
        }

        private decimal __wLast5MonthsABRolling;
        public decimal wLast5MonthsABRolling {
            get { return this.__wLast5MonthsABRolling; }
            set {
                Set(() => wLast5MonthsABRolling, ref __wLast5MonthsABRolling, value);
                RaisePropertyChanged("wLast5MonthsABRolling");
            }
        }

        private decimal __wLast5MonthsARollingWithDownliner;
        public decimal wLast5MonthsARollingWithDownliner {
            get { return this.__wLast5MonthsARollingWithDownliner; }
            set {
                Set(() => wLast5MonthsARollingWithDownliner, ref __wLast5MonthsARollingWithDownliner, value);
                RaisePropertyChanged("wLast5MonthsARollingWithDownliner");
            }
        }

        private decimal __wLast5MonthsBRollingWithDownliner;
        public decimal wLast5MonthsBRollingWithDownliner {
            get { return this.__wLast5MonthsBRollingWithDownliner; }
            set {
                Set(() => wLast5MonthsBRollingWithDownliner, ref __wLast5MonthsBRollingWithDownliner, value);
                RaisePropertyChanged("wLast5MonthsBRollingWithDownliner");
            }
        }

        private decimal __wLast5MonthsABRollingWithDownliner;
        public decimal wLast5MonthsABRollingWithDownliner {
            get { return this.__wLast5MonthsABRollingWithDownliner; }
            set {
                Set(() => wLast5MonthsABRollingWithDownliner, ref __wLast5MonthsABRollingWithDownliner, value);
                RaisePropertyChanged("wLast5MonthsABRollingWithDownliner");
            }
        }

        private decimal __wLast6MonthsARolling;
        public decimal wLast6MonthsARolling {
            get { return this.__wLast6MonthsARolling; }
            set {
                Set(() => wLast6MonthsARolling, ref __wLast6MonthsARolling, value);
                RaisePropertyChanged("wLast6MonthsARolling");
            }
        }

        private decimal __wLast6MonthsBRolling;
        public decimal wLast6MonthsBRolling {
            get { return this.__wLast6MonthsBRolling; }
            set {
                Set(() => wLast6MonthsBRolling, ref __wLast6MonthsBRolling, value);
                RaisePropertyChanged("wLast6MonthsBRolling");
            }
        }

        private decimal __wLast6MonthsABRolling;
        public decimal wLast6MonthsABRolling {
            get { return this.__wLast6MonthsABRolling; }
            set {
                Set(() => wLast6MonthsABRolling, ref __wLast6MonthsABRolling, value);
                RaisePropertyChanged("wLast6MonthsABRolling");
            }
        }

        private decimal __wLast6MonthsARollingWithDownliner;
        public decimal wLast6MonthsARollingWithDownliner {
            get { return this.__wLast6MonthsARollingWithDownliner; }
            set {
                Set(() => wLast6MonthsARollingWithDownliner, ref __wLast6MonthsARollingWithDownliner, value);
                RaisePropertyChanged("wLast6MonthsARollingWithDownliner");
            }
        }

        private decimal __wLast6MonthsBRollingWithDownliner;
        public decimal wLast6MonthsBRollingWithDownliner {
            get { return this.__wLast6MonthsBRollingWithDownliner; }
            set {
                Set(() => wLast6MonthsBRollingWithDownliner, ref __wLast6MonthsBRollingWithDownliner, value);
                RaisePropertyChanged("wLast6MonthsBRollingWithDownliner");
            }
        }

        private decimal __wLast6MonthsABRollingWithDownliner;
        public decimal wLast6MonthsABRollingWithDownliner {
            get { return this.__wLast6MonthsABRollingWithDownliner; }
            set {
                Set(() => wLast6MonthsABRollingWithDownliner, ref __wLast6MonthsABRollingWithDownliner, value);
                RaisePropertyChanged("wLast6MonthsABRollingWithDownliner");
            }
        }
        private bool __isDetailEnable = true;
        public bool IsDetailEnable {
            get { return this.__isDetailEnable; }
            set {
                Set(() => IsDetailEnable, ref __isDetailEnable, value);
            }
        }

        #region constructor
        public AccountRelationshipsAnalysisDtlViewModel() {
            __agentRepository = new AgentRepository();
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ACCOUNTRELATIONSHIPSANALYSISDTLVIEW;
            ModuleTitle = "ACCOUNTRELATIONSHIPSANALYSISDTLVIEW";
            TitleName = Lang.typeACCOUNTRELATIONSHIPSANALYSIS_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //No Insert only update
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                __agentCodeIn = ParamIn.bAgentCodeIn;
            }
            LoadAccountAnalysisAgentInfo();
            LoadAccountAnalysisAgentRolling();
            LoadAccountAnalysis();
            LoadDefaultValueForDownliner();
            LoadDefaultValueFromUpliners();
            LoadDropDown();
            DownlineSettingsType = DefaultValueFromUpliners.wUplineSettingsType ?? "DEF";

        }
        #endregion

        #region private function
        private void LoadAccountAnalysis() {
            GetAccountAnalysisRt _rt = new GetAccountAnalysisRt() {
                pwAgentCodeIn = __agentCodeIn,
                pwLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            GetAccountAnalysisRp _u = __agentRepository.GetAccountAnalysis(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    GetAccountAnalysisResult[] _res = _u.wLst;
                    AccountAnalysisData = _res.FirstOrDefault();
                    AccountStatus = AccountAnalysisData.wAccountStatus;
                    AccountSubStatus = AccountAnalysisData.wAccountSubStatus;

                } else {
                    AccountAnalysisData = new GetAccountAnalysisResult();
                }
            }
        }

        private void LoadAccountAnalysisAgentInfo() {
            GetAccountAnalysisAgentInfoRt _rt = new GetAccountAnalysisAgentInfoRt() {
                pwAgentCodeIn = __agentCodeIn,
                pwLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            GetAccountAnalysisAgentInfoRp _u = __agentRepository.GetAccountAnalysisAgentInfo(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    GetAccountAnalysisAgentInfoResult[] _res = _u.wLst;
                    AccountAnalysisAgentInfoData = _res.FirstOrDefault();
                    AccountStatus = AccountAnalysisAgentInfoData.wStatus.ToString();
                    if (AccountStatus == "T") {
                        IsDetailEnable = false;
                    }
                } else {
                    AccountAnalysisAgentInfoData = new GetAccountAnalysisAgentInfoResult();
                }
            }
        }

        private void LoadAccountAnalysisAgentRolling() {
            string _thisMonth = __todayDateTime.ToString("yyyyMM");
            string _lastMonth = __todayDateTime.AddMonths(-1).ToString("yyyyMM");
            string _last2Month = __todayDateTime.AddMonths(-2).ToString("yyyyMM");
            string _last3Month = __todayDateTime.AddMonths(-3).ToString("yyyyMM");
            string _last4Month = __todayDateTime.AddMonths(-4).ToString("yyyyMM");
            string _last5Month = __todayDateTime.AddMonths(-5).ToString("yyyyMM");
            string _last6Month = __todayDateTime.AddMonths(-6).ToString("yyyyMM");
            GetAccountAnalysisAgentRollingRt _rt = new GetAccountAnalysisAgentRollingRt() {
                pAgentCodeIn = __agentCodeIn,
                pYearMth = _thisMonth,
                bIp = LoginInfo.wCurrentIp
            };

            GetAccountAnalysisAgentRollingRp _u = __agentRepository.GetAccountAnalysisAgentRolling(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    GetAccountAnalysisAgentRollingResult[] _res = _u.wLst;
                    foreach (var item in _res) {

                        if (item.wYearMth == _thisMonth) {

                            wThisMonthsARolling = item.wSoleRollingA;
                            wThisMonthsBRolling = item.wSoleRollingB;
                            wThisMonthsABRolling = item.wSoleRollingA + item.wSoleRollingB;

                            wThisMonthsARollingWithDownliner = item.wLineRollingA;
                            wThisMonthsBRollingWithDownliner = item.wLineRollingB;
                            wThisMonthsABRollingWithDownliner = item.wLineRollingA + item.wLineRollingB;

                        } else if (item.wYearMth == _lastMonth) {

                            wLastMonthsARolling = item.wSoleRollingA;
                            wLastMonthsBRolling = item.wSoleRollingB;
                            wLastMonthsABRolling = item.wSoleRollingA + item.wSoleRollingB;

                            wLastMonthsARollingWithDownliner = item.wLineRollingA;
                            wLastMonthsBRollingWithDownliner = item.wLineRollingB;
                            wLastMonthsABRollingWithDownliner = item.wLineRollingA + item.wLineRollingB;

                        } else if (item.wYearMth == _last2Month) {

                            wLast2MonthsARolling = item.wSoleRollingA;
                            wLast2MonthsBRolling = item.wSoleRollingB;
                            wLast2MonthsABRolling = item.wSoleRollingA + item.wSoleRollingB;

                            wLast2MonthsARollingWithDownliner = item.wLineRollingA;
                            wLast2MonthsBRollingWithDownliner = item.wLineRollingB;
                            wLast2MonthsABRollingWithDownliner = item.wLineRollingA + item.wLineRollingB;

                        } else if (item.wYearMth == _last3Month) {

                            wLast3MonthsARolling = item.wSoleRollingA;
                            wLast3MonthsBRolling = item.wSoleRollingB;
                            wLast3MonthsABRolling = item.wSoleRollingA + item.wSoleRollingB;

                            wLast3MonthsARollingWithDownliner = item.wLineRollingA;
                            wLast3MonthsBRollingWithDownliner = item.wLineRollingB;
                            wLast3MonthsABRollingWithDownliner = item.wLineRollingA + item.wLineRollingB;

                        } else if (item.wYearMth == _last4Month) {

                            wLast4MonthsARolling = item.wSoleRollingA;
                            wLast4MonthsBRolling = item.wSoleRollingB;
                            wLast4MonthsABRolling = item.wSoleRollingA + item.wSoleRollingB;

                            wLast4MonthsARollingWithDownliner = item.wLineRollingA;
                            wLast4MonthsBRollingWithDownliner = item.wLineRollingB;
                            wLast4MonthsABRollingWithDownliner = item.wLineRollingA + item.wLineRollingB;

                        } else if (item.wYearMth == _last5Month) {

                            wLast5MonthsARolling = item.wSoleRollingA;
                            wLast5MonthsBRolling = item.wSoleRollingB;
                            wLast5MonthsABRolling = item.wSoleRollingA + item.wSoleRollingB;

                            wLast5MonthsARollingWithDownliner = item.wLineRollingA;
                            wLast5MonthsBRollingWithDownliner = item.wLineRollingB;
                            wLast5MonthsABRollingWithDownliner = item.wLineRollingA + item.wLineRollingB;

                        } else if (item.wYearMth == _last6Month) {

                            wLast6MonthsARolling = item.wSoleRollingA;
                            wLast6MonthsBRolling = item.wSoleRollingB;
                            wLast6MonthsABRolling = item.wSoleRollingA + item.wSoleRollingB;

                            wLast6MonthsARollingWithDownliner = item.wLineRollingA;
                            wLast6MonthsBRollingWithDownliner = item.wLineRollingB;
                            wLast6MonthsABRollingWithDownliner = item.wLineRollingA + item.wLineRollingB;

                        }
                    }
                }
            }
        }

        private void LoadDropDown() {
            DownlineSettingsContactLst = LookupLst.Get("DOWNLINE_SETTINGS_CONTACT").ToList();
            DownlineSettingsGeneralLst = LookupLst.Get("DOWNLINE_SETTINGS_GENERAL").ToList();
            DownlineSettingsExpensesLst = LookupLst.Get("DOWNLINE_SETTINGS_EXPENSES").ToList();
            DownlineSettingsReminderLst = LookupLst.Get("DOWNLINE_SETTINGS_REMINDER").ToList();
            AccountStatusLst = LookupLst.Get("ACCOUNT_STATUS").ToList();
            AccountSubStatusLst = LookupLst.Get("ACCOUNT_SUB_STATUS").ToList();
            DownlineSettingsTypeLst = LookupLst.Get("DOWNLINE_SETTINGS_TYPE").ToList();
        }

        private void LoadDefaultValueForDownliner() {
            GetDownlineSettingsRt _rt = new GetDownlineSettingsRt() {
                pAgentCodeIn = __agentCodeIn,
                pForDownline = 1,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            GetDownlineSettingsRp _u = __agentRepository.GetDownlineSettings(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    GetDownlineSettingsResult[] _res = _u.wLst;
                    DefaultValueForDownliner = _res.FirstOrDefault();
                    IsMeetingReminder = DefaultValueForDownliner.wIsMeetingReminder;
                    IsEventReminder = DefaultValueForDownliner.wIsEventReminder;
                    IsGiftReminder = DefaultValueForDownliner.wIsGiftReminder;
                    IsInvitationReminder = DefaultValueForDownliner.wIsInvitationReminder;
                    IsBirthdayReminder = DefaultValueForDownliner.wIsBirthdayReminder;
                    IsProvideRepaymentStatus = DefaultValueForDownliner.wIsProvideRepaymentStatus;
                    BirthdayMealPresentArrangement = DefaultValueForDownliner.wBirthdayMealPresentArrangement;
                    TargetAchievedGift = DefaultValueForDownliner.wTargetAchievedGift;
                    EventInvitation = DefaultValueForDownliner.wEventInvitation;
                    WaytoRemind = DefaultValueForDownliner.wWaytoRemind;
                    IsResponsibleForExpenses = DefaultValueForDownliner.wIsResponsibleForExpenses;
                    IsContactInBarrierLanRegion = DefaultValueForDownliner.wIsContactInBarrierLanRegion;
                    IsNotContactInWorld = DefaultValueForDownliner.wIsNotContactInWorld;

                } else {
                    DefaultValueForDownliner = new GetDownlineSettingsResult();
                    IsMeetingReminder = string.Empty;
                    IsEventReminder = string.Empty;
                    IsGiftReminder = string.Empty;
                    IsInvitationReminder = string.Empty;
                    IsBirthdayReminder = string.Empty;
                    IsProvideRepaymentStatus = string.Empty;
                    BirthdayMealPresentArrangement = string.Empty;
                    TargetAchievedGift = string.Empty;
                    EventInvitation = string.Empty;
                    WaytoRemind = string.Empty;
                    IsResponsibleForExpenses = string.Empty;
                    IsContactInBarrierLanRegion = string.Empty;
                    IsNotContactInWorld = string.Empty;
                }
            }
        }

        private void LoadDefaultValueFromUpliners() {
            GetDownlineSettingsRt _rt = new GetDownlineSettingsRt() {
                pAgentCodeIn = __agentCodeIn,
                pForDownline = 0,
                pUplineSettingType = DownlineSettingsType,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            GetDownlineSettingsRp _u = __agentRepository.GetDownlineSettings(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    GetDownlineSettingsResult[] _res = _u.wLst;
                    DefaultValueFromUpliners = _res.FirstOrDefault();
                    IsMeetingReminderUpliner = DefaultValueFromUpliners.wIsMeetingReminder;
                    IsEventReminderUpliner = DefaultValueFromUpliners.wIsEventReminder;
                    IsGiftReminderUpliner = DefaultValueFromUpliners.wIsGiftReminder;
                    IsInvitationReminderUpliner = DefaultValueFromUpliners.wIsInvitationReminder;
                    IsBirthdayReminderUpliner = DefaultValueFromUpliners.wIsBirthdayReminder;
                    IsProvideRepaymentStatusUpliner = DefaultValueFromUpliners.wIsProvideRepaymentStatus;
                    BirthdayMealPresentArrangementUpliner = DefaultValueFromUpliners.wBirthdayMealPresentArrangement;
                    TargetAchievedGiftUpliner = DefaultValueFromUpliners.wTargetAchievedGift;
                    EventInvitationUpliner = DefaultValueFromUpliners.wEventInvitation;
                    WaytoRemindUpliner = DefaultValueFromUpliners.wWaytoRemind;
                    IsResponsibleForExpensesUpliner = DefaultValueFromUpliners.wIsResponsibleForExpenses;

                } else {
                    var RowId = (DefaultValueFromUpliners != null) ? DefaultValueFromUpliners.RowID : 0;

                    DefaultValueFromUpliners = new GetDownlineSettingsResult();
                    if (DownlineSettingsType == "DEF") {
                        //DownlineSettingsType = "NIL";
                        DefaultValueFromUpliners.RowID = RowId;
                    }
                    IsMeetingReminderUpliner = string.Empty;
                    IsEventReminderUpliner = string.Empty;
                    IsGiftReminderUpliner = string.Empty;
                    IsInvitationReminderUpliner = string.Empty;
                    IsBirthdayReminderUpliner = string.Empty;
                    IsProvideRepaymentStatusUpliner = string.Empty;
                    BirthdayMealPresentArrangementUpliner = string.Empty;
                    TargetAchievedGiftUpliner = string.Empty;
                    EventInvitationUpliner = string.Empty;
                    WaytoRemindUpliner = string.Empty;
                    IsResponsibleForExpensesUpliner = string.Empty;
                }
            }
        }

        private void EnableDisableFieldsFromUpliners() {
            if (!string.IsNullOrWhiteSpace(DownlineSettingsType)) {
                if (DownlineSettingsType == "CUS") {
                    LoadDefaultValueFromUpliners();
                    IsEnableMeetingReminderDownliner = true;
                    IsEnableEventReminderDownliner = true;
                    IsEnableGiftReminderDownliner = true;
                    IsEnableGiftRemarks = true;
                    IsEnableInvitationReminderDownliner = true;
                    IsEnableDownlinerBirthdayReminder = true;
                    IsEnableProvideDownlinerRepaymentStatus = true;
                    IsEnableBirthdayMealPresentArrangement = true;
                    IsEnableTargetAchievedGift = true;
                    IsEnableEventInvitation = true;
                    IsEnableWayToRemind = true;
                    IsEnableWayToRemindRemarks = true;
                    IsEnableResponsibleExpensesDownliner = true;

                } else if (DownlineSettingsType == "DEF") {
                    LoadDefaultValueFromUpliners();
                    IsEnableMeetingReminderDownliner = false;
                    IsEnableEventReminderDownliner = false;
                    IsEnableGiftReminderDownliner = false;
                    IsEnableGiftRemarks = false;
                    IsEnableInvitationReminderDownliner = false;
                    IsEnableDownlinerBirthdayReminder = false;
                    IsEnableProvideDownlinerRepaymentStatus = false;
                    IsEnableBirthdayMealPresentArrangement = false;
                    IsEnableTargetAchievedGift = false;
                    IsEnableEventInvitation = false;
                    IsEnableWayToRemind = false;
                    IsEnableWayToRemindRemarks = false;
                    IsEnableResponsibleExpensesDownliner = false;
                } else if (DownlineSettingsType == "NIL") {
                    LoadDefaultValueFromUpliners();
                    IsMeetingReminderUpliner = string.Empty;
                    IsEventReminderUpliner = string.Empty;
                    IsGiftReminderUpliner = string.Empty;
                    DefaultValueFromUpliners.wGiftRemark = string.Empty;
                    IsInvitationReminderUpliner = string.Empty;
                    IsBirthdayReminderUpliner = string.Empty;
                    IsProvideRepaymentStatusUpliner = string.Empty;
                    BirthdayMealPresentArrangementUpliner = string.Empty;
                    TargetAchievedGiftUpliner = string.Empty;
                    EventInvitationUpliner = string.Empty;
                    WaytoRemindUpliner = string.Empty;
                    DefaultValueFromUpliners.wWaytoRemindRemarks = string.Empty;
                    IsResponsibleForExpensesUpliner = string.Empty;

                    IsEnableMeetingReminderDownliner = false;
                    IsEnableEventReminderDownliner = false;
                    IsEnableGiftReminderDownliner = false;
                    IsEnableGiftRemarks = false;
                    IsEnableInvitationReminderDownliner = false;
                    IsEnableDownlinerBirthdayReminder = false;
                    IsEnableProvideDownlinerRepaymentStatus = false;
                    IsEnableBirthdayMealPresentArrangement = false;
                    IsEnableTargetAchievedGift = false;
                    IsEnableEventInvitation = false;
                    IsEnableWayToRemind = false;
                    IsEnableWayToRemindRemarks = false;
                    IsEnableResponsibleExpensesDownliner = false;
                }
            }
        }
        #endregion

        #region Command
        private ICommand __editRelationship;
        public ICommand editRelationship {
            get {
                if (__editRelationship == null)
                    __editRelationship = new RelayCommand<object>((param) => EditRelationship(param));
                return __editRelationship;
            }
        }

        private void EditRelationship(object pRecord) {

        }

        public override bool Before_SaveCommand() {
            return base.Before_SaveCommand();
        }

        private string ConvertMultiBoolToString(bool ET, bool Owner, bool Agent, bool NoNeed) {
            string _rtn = string.Empty;
            string[] _rtnArray = new string[3] { ET ? "ET" : "", Owner ? "OWNER" : "", Agent ? "AGENT" : "" };
            if (NoNeed) {
                _rtn = "NO";
            } else if (ET || Owner || Agent) {
                _rtn = String.Join(",", _rtnArray.Where(s => !string.IsNullOrEmpty(s)));
            } else {
                _rtn = "";
            }
            return _rtn;
        }

        public override void Run_SaveCommand() {
            ActionAccountRelationshipsAnalysisRt rt = new ActionAccountRelationshipsAnalysisRt { bIp = LoginInfo.wCurrentIp };
            rt.pResult = new ActionAccountRelationshipsAnalysisSubResult();
            ActionType typeOfAction = ActionType.INSERT;
            try {
                SetAccountRelationshipDownlineSettingsResult setDownlineSettingsResult = new SetAccountRelationshipDownlineSettingsResult() {
                    RowID = DefaultValueForDownliner.RowID,
                    wIsMeetingReminder = string.IsNullOrWhiteSpace(IsMeetingReminder) ? string.Empty : IsMeetingReminder, //DefaultValueForDownliner.wIsMeetingReminder,
                    wIsEventReminder = string.IsNullOrWhiteSpace(IsEventReminder) ? string.Empty : IsEventReminder,
                    wIsGiftReminder = string.IsNullOrWhiteSpace(IsGiftReminder) ? string.Empty : IsGiftReminder,
                    wGiftRemark = string.IsNullOrWhiteSpace(DefaultValueForDownliner.wGiftRemark) ? string.Empty : DefaultValueForDownliner.wGiftRemark,
                    wIsInvitationReminder = string.IsNullOrWhiteSpace(IsInvitationReminder) ? string.Empty : IsInvitationReminder,
                    wIsBirthdayReminder = string.IsNullOrWhiteSpace(IsBirthdayReminder) ? string.Empty : IsBirthdayReminder,
                    wIsProvideRepaymentStatus = string.IsNullOrWhiteSpace(IsProvideRepaymentStatus) ? string.Empty : IsProvideRepaymentStatus,
                    //wBirthdayMealPresentArrangement = string.IsNullOrWhiteSpace(BirthdayMealPresentArrangement) ? string.Empty : BirthdayMealPresentArrangement,
                    //wTargetAchievedGift = string.IsNullOrWhiteSpace(TargetAchievedGift) ? string.Empty : TargetAchievedGift,
                    //wEventInvitation = string.IsNullOrWhiteSpace(EventInvitation) ? string.Empty : EventInvitation,
                    wBirthdayMealPresentArrangement = ConvertMultiBoolToString(BirthdayMealPresentArrangement_ET, BirthdayMealPresentArrangement_Owner, BirthdayMealPresentArrangement_Agent, BirthdayMealPresentArrangement_No),
                    wTargetAchievedGift = ConvertMultiBoolToString(TargetAchievedGift_ET, TargetAchievedGift_Owner, TargetAchievedGift_Agent, TargetAchievedGift_No),
                    wEventInvitation = ConvertMultiBoolToString(EventInvitation_ET, EventInvitation_Owner, EventInvitation_Agent, EventInvitation_No),
                    wWaytoRemind = string.IsNullOrWhiteSpace(WaytoRemind) ? string.Empty : WaytoRemind,
                    wWaytoRemindRemarks = string.IsNullOrWhiteSpace(DefaultValueForDownliner.wWaytoRemindRemarks) ? string.Empty : DefaultValueForDownliner.wWaytoRemindRemarks,
                    wIsResponsibleForExpenses = string.IsNullOrWhiteSpace(IsResponsibleForExpenses) ? string.Empty : IsResponsibleForExpenses,
                    wUplineSettingsType = "DEF",
                    wIsContactInBarrierLanRegion = string.IsNullOrWhiteSpace(IsContactInBarrierLanRegion) ? string.Empty : IsContactInBarrierLanRegion,
                    wIsNotContactInWorld = string.IsNullOrWhiteSpace(IsNotContactInWorld) ? string.Empty : IsNotContactInWorld,
                    wAgentCodeIn = __agentCodeIn,
                    wDownlineAgentCodeIn = null,
                    wCrtBy = (DefaultValueForDownliner.RowID > 0) ? DefaultValueForDownliner.wCrtBy : (long)LoginInfo.wUserRid,
                    wCrtDt = (DefaultValueForDownliner.RowID > 0) ? DefaultValueForDownliner.wCrtDt : DateTime.Now,
                    wUpdDt = DateTime.Now,
                    wUpdBy = (long)LoginInfo.wUserRid
                };

                SetAccountRelationshipUplinerSettingsResult setUplinerSettingResult = new SetAccountRelationshipUplinerSettingsResult() {
                    RowID = DefaultValueFromUpliners.RowID,
                    wIsMeetingReminder = string.IsNullOrWhiteSpace(IsMeetingReminderUpliner) ? string.Empty : IsMeetingReminderUpliner,
                    wIsEventReminder = string.IsNullOrWhiteSpace(IsEventReminderUpliner) ? string.Empty : IsEventReminderUpliner,
                    wIsGiftReminder = string.IsNullOrWhiteSpace(IsGiftReminderUpliner) ? string.Empty : IsGiftReminderUpliner,
                    wGiftRemark = string.IsNullOrWhiteSpace(DefaultValueFromUpliners.wGiftRemark) ? string.Empty : DefaultValueFromUpliners.wGiftRemark,
                    wIsInvitationReminder = string.IsNullOrWhiteSpace(IsInvitationReminderUpliner) ? string.Empty : IsInvitationReminderUpliner,
                    wIsBirthdayReminder = string.IsNullOrWhiteSpace(IsBirthdayReminderUpliner) ? string.Empty : IsBirthdayReminderUpliner,
                    wIsProvideRepaymentStatus = string.IsNullOrWhiteSpace(IsProvideRepaymentStatusUpliner) ? string.Empty : IsProvideRepaymentStatusUpliner,
                    wBirthdayMealPresentArrangement = ConvertMultiBoolToString(BirthdayMealPresentArrangementUpliner_ET, BirthdayMealPresentArrangementUpliner_Owner, BirthdayMealPresentArrangementUpliner_Agent, BirthdayMealPresentArrangementUpliner_No),
                    wTargetAchievedGift = ConvertMultiBoolToString(TargetAchievedGiftUpliner_ET, TargetAchievedGiftUpliner_Owner, TargetAchievedGiftUpliner_Agent, TargetAchievedGiftUpliner_No),
                    wEventInvitation = ConvertMultiBoolToString(EventInvitationUpliner_ET, EventInvitationUpliner_Owner, EventInvitationUpliner_Agent, EventInvitationUpliner_No),
                    // wBirthdayMealPresentArrangement = string.IsNullOrWhiteSpace(BirthdayMealPresentArrangementUpliner) ? string.Empty : BirthdayMealPresentArrangementUpliner,
                    // wTargetAchievedGift = string.IsNullOrWhiteSpace(TargetAchievedGiftUpliner) ? string.Empty : TargetAchievedGiftUpliner,
                    // wEventInvitation = string.IsNullOrWhiteSpace(EventInvitationUpliner) ? string.Empty : EventInvitationUpliner,
                    wWaytoRemind = string.IsNullOrWhiteSpace(WaytoRemindUpliner) ? string.Empty : WaytoRemindUpliner,
                    wWaytoRemindRemarks = string.IsNullOrWhiteSpace(DefaultValueFromUpliners.wWaytoRemindRemarks) ? string.Empty : DefaultValueFromUpliners.wWaytoRemindRemarks,
                    wIsResponsibleForExpenses = string.IsNullOrWhiteSpace(IsResponsibleForExpensesUpliner) ? string.Empty : IsResponsibleForExpensesUpliner,
                    wUplineSettingsType = string.IsNullOrWhiteSpace(DownlineSettingsType) ? string.Empty : DownlineSettingsType,
                    wIsContactInBarrierLanRegion = "",
                    wIsNotContactInWorld = "",
                    wAgentCodeIn = (DefaultValueFromUpliners.RowID > 0) ? DefaultValueFromUpliners.wAgentCodeIn : __agentCodeIn, // "4000025393",//"1000010182",// will get the upline agent from the list view data
                    wDownlineAgentCodeIn = __agentCodeIn,
                    wCrtBy = (DefaultValueFromUpliners.RowID > 0) ? DefaultValueFromUpliners.wCrtBy : (long)LoginInfo.wUserRid,
                    wCrtDt = (DefaultValueFromUpliners.RowID > 0) ? DefaultValueFromUpliners.wCrtDt : DateTime.Now,
                    wUpdDt = DateTime.Now,
                    wUpdBy = (long)LoginInfo.wUserRid
                };

                SetAccountAnalysisResult setAccountAnalysisResult = new SetAccountAnalysisResult() {
                    RowID = AccountAnalysisData.RowID,
                    wListSameNameAccount = string.IsNullOrWhiteSpace(AccountAnalysisData.wListSameNameAccount) ? string.Empty : AccountAnalysisData.wListSameNameAccount,
                    wRelationship = string.IsNullOrWhiteSpace(AccountAnalysisData.wRelationship) ? string.Empty : AccountAnalysisData.wRelationship,
                    wUplineRelation = string.IsNullOrWhiteSpace(AccountAnalysisData.wUplineRelation) ? string.Empty : AccountAnalysisData.wUplineRelation,
                    wOtherBettingType = string.IsNullOrWhiteSpace(AccountAnalysisData.wOtherBettingType) ? string.Empty : AccountAnalysisData.wOtherBettingType,
                    wOperation = string.IsNullOrWhiteSpace(AccountAnalysisData.wOperation) ? string.Empty : AccountAnalysisData.wOperation,
                    wBRolling = string.IsNullOrWhiteSpace(AccountAnalysisData.wBRolling) ? string.Empty : AccountAnalysisData.wBRolling,
                    wCardGame = string.IsNullOrWhiteSpace(AccountAnalysisData.wCardGame) ? string.Empty : AccountAnalysisData.wCardGame,
                    wTripRecord = string.IsNullOrWhiteSpace(AccountAnalysisData.wTripRecord) ? string.Empty : AccountAnalysisData.wTripRecord,
                    wReturnToMarketingDept = string.IsNullOrWhiteSpace(AccountAnalysisData.wReturnToMarketingDept) ? string.Empty : AccountAnalysisData.wReturnToMarketingDept,
                    wWorkWithCash = string.IsNullOrWhiteSpace(AccountAnalysisData.wWorkWithCash) ? string.Empty : AccountAnalysisData.wWorkWithCash,
                    wEventsWithSpecialApproval = string.IsNullOrWhiteSpace(AccountAnalysisData.wEventsWithSpecialApproval) ? string.Empty : AccountAnalysisData.wEventsWithSpecialApproval,
                    wOtherLineGroup = string.IsNullOrWhiteSpace(AccountAnalysisData.wOtherLineGroup) ? string.Empty : AccountAnalysisData.wOtherLineGroup,
                    wRemarks = string.IsNullOrWhiteSpace(AccountAnalysisData.wRemarks) ? string.Empty : AccountAnalysisData.wRemarks,
                    wAgentCodeIn = __agentCodeIn,
                    wAccountStatus = string.IsNullOrWhiteSpace(AccountStatus) ? string.Empty : AccountStatus,
                    wAccountSubStatus = string.IsNullOrWhiteSpace(AccountSubStatus) ? string.Empty : AccountSubStatus,
                    wCrtBy = (AccountAnalysisData.RowID > 0) ? AccountAnalysisData.wCrtBy : (long)LoginInfo.wUserRid,
                    wCrtDt = (AccountAnalysisData.RowID > 0) ? AccountAnalysisData.wCrtDt : DateTime.Now,
                    wUpdDt = DateTime.Now,
                    wUpdBy = (long)LoginInfo.wUserRid
                };

                rt.pResult.pSetAccountRelationshipDownlineSettingsResult = setDownlineSettingsResult;
                rt.pResult.pSetAccountRelationshipUplinerSettingsResult = setUplinerSettingResult;
                rt.pResult.pSetAccountAnalysisResult = setAccountAnalysisResult;
                rt.bActionType = (DefaultValueForDownliner.RowID > 0) ? ActionType.UPDATE.ToString().ToCharArray()[0] : ActionType.INSERT.ToString().ToCharArray()[0];
                typeOfAction = (DefaultValueForDownliner.RowID > 0) ? ActionType.UPDATE : ActionType.INSERT;
                __agentRepository.ActionAccountRelationshipsAnalysis(rt, typeOfAction);
                Run_CloseCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeACCOUNTRELATIONSHIPSANALYSIS_Core, typeOfAction.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
    }

    #endregion

}
