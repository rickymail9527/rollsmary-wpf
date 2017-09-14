using System.Collections.Generic;
using System.Collections.ObjectModel;

using RollsMary.Core.Model;
using RollsMary.Base.ViewModel;

namespace RollsMary.Core.ViewModel.Design {

    public class AgentNavigateHistoryViewModel : ViewModelBase {

        public ObservableCollection<AgentNavigateHistory> AgentNavigateHistoryList {
            get {
                List<AgentNavigateHistory> _list = new List<AgentNavigateHistory>();
                _list.Add(new AgentNavigateHistory() { AgentName = "AAA11111" });
                _list.Add(new AgentNavigateHistory() { AgentName = "CCC11111" });
                _list.Add(new AgentNavigateHistory() { AgentName = "BBB11111" });

                return new ObservableCollection<AgentNavigateHistory>(_list);
            }
        }
    }
}