using RollsMary.Base.View;
using System;
using System.Collections.Generic;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for InterestRateDtl.xaml
    /// </summary>
    public partial class InterestRateDtlView : BaseCore {

        public InterestRateDtlView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.InterestRateDtl(null);
            InitializeComponent();

            what();
        }

        public InterestRateDtlView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.InterestRateDtl(pKey);
            InitializeComponent();

            what();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.InterestRateDtl(null);
        }

        public void what() {


            var lstYears = new List<string>();
            int thisYear = DateTime.UtcNow.AddHours(8).Year;
            for (int i = thisYear - 3; i <= thisYear + 3; i++) {
                lstYears.Add(i.ToString());
            }
            cbYear.ItemsSource = lstYears;
            List<string> lstMonths = new List<string>();
            for (int i = 1; i <= 12; i++) {
                string paddingStr = "0";

                if (i / 10 == 0)
                    lstMonths.Add(paddingStr + i.ToString());
                else
                    lstMonths.Add(i.ToString());
            }
            cbMonth.ItemsSource = lstMonths;

        }
    }
}
