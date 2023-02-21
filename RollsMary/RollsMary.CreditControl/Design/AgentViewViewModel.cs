using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;

using RollsMary.Base.ViewModel;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Resources;
using RollsMary.CreditControl.Model;

using System.Collections.ObjectModel;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;


namespace RollsMary.CreditControl.Design {
    public class AgentViewViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public ObservableCollection<AgentListModel> AgentList {
            get {
                return new ObservableCollection<AgentListModel>() { 
            new AgentListModel() { 
                        wTitle = "(AAV)005組 616 陳生貴姓",
                        wStatus = "A",
                        wAmountHKD = 1200000,
                        wAlmostDueHKD = 2000000,
                        wCredit= 12000000,
                        wOverdueHKD = 5000000,
                        wPenaltyHKD =200000000},
                    new AgentListModel() { 
                        wTitle = "(AAV)005組 9394 陳小姐",
                        wStatus = "T",
                        wAmountHKD = 1200000,
                        wAlmostDueHKD = 2000000,
                        wCredit= 12000000,
                        wOverdueHKD = 5000000,
                        wPenaltyHKD =200000000}
                };
            }
        }
    }
    


}