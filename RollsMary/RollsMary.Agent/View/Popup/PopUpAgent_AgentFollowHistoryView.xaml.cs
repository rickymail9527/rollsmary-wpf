using System;
using RollsMary.Base.View;

namespace RollsMary.Agent.View.Popup
{
    /// <summary>
    /// Interaction logic for PopUpAgent_eCommunicationView.xaml
    /// </summary>
    public partial class PopUpAgent_AgentFollowHistoryView : BaseCore
    {
        public PopUpAgent_AgentFollowHistoryView()
        {
            this.DataContext = Agent.ViewModel.ViewModelLocator.PopUpAgent_AgentFollowHistoryView(null);
            InitializeComponent();
        }

        public PopUpAgent_AgentFollowHistoryView(string pKey = null)
       {
            this.DataContext = Agent.ViewModel.ViewModelLocator.PopUpAgent_AgentFollowHistoryView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel()
        {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopUpAgent_AgentFollowHistoryView(null);
        }
    }
}
