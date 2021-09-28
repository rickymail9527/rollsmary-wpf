using System.Drawing;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Base.View.UserControls.General {
    /// <summary>
    /// Interaction logic for UcUcBadgeViewView.xaml
    /// </summary>
    public partial class UcBadgeView : UserControl {
        #region Dependency Properties

        public static readonly DependencyProperty CountProperty =
            DependencyProperty.Register("Count", typeof(int), typeof(UcBadgeView));

        public static readonly DependencyProperty ShowDropShadowProperty =
            DependencyProperty.Register("ShowDropShadow", typeof(bool), typeof(UcBadgeView), new PropertyMetadata(true));

        public static readonly DependencyProperty BadgeMarginOffsetProperty =
            DependencyProperty.Register("BadgeMarginOffset", typeof(Thickness), typeof(UcBadgeView));

        public static readonly DependencyProperty BadgeBackgroundProperty =
            DependencyProperty.Register("BadgeBackground", typeof(Brush), typeof(UcBadgeView), new PropertyMetadata(Brushes.Red));

        public static readonly DependencyProperty BadgeForegroundProperty =
            DependencyProperty.Register("BadgeForeground", typeof(Brush), typeof(UcBadgeView), new PropertyMetadata(Brushes.White));

        #endregion Dependency Properties

        private const string MANY_RECORDS_DISPLAY = "99+";
        #region Constructor

        /// <summary>
        /// Initializes a new instance of the <see cref="UcBadgeView"/> class.
        /// </summary>
        public UcBadgeView() {
            this.InitializeComponent();
        }

        #endregion Constructor

        #region Properties

        /// <summary>
        /// Gets or sets a value indicating whether [show drop shadow].
        /// </summary>
        /// <value>
        ///   <c>true</c> if [show drop shadow]; otherwise, <c>false</c>.
        /// </value>
        public bool ShowDropShadow {
            get => (bool)this.GetValue(ShowDropShadowProperty);
            set => this.SetValue(ShowDropShadowProperty, value);
        }

        /// <summary>
        /// Gets or sets the badge margin offset.
        /// </summary>
        /// <value>
        /// The badge margin offset.
        /// </value>
        public Thickness BadgeMarginOffset {
            get => (Thickness)this.GetValue(BadgeMarginOffsetProperty);
            set => this.SetValue(BadgeMarginOffsetProperty, value);
        }

        /// <summary>
        /// Gets or sets the badge background.
        /// </summary>
        /// <value>
        /// The badge background.
        /// </value>
        public Brush BadgeBackground {
            get => (Brush)this.GetValue(BadgeBackgroundProperty);
            set => this.SetValue(BadgeBackgroundProperty, value);
        }

        /// <summary>
        /// Gets or sets the badge foreground.
        /// </summary>
        /// <value>
        /// The badge foreground.
        /// </value>
        public Brush BadgeForeground {
            get => (Brush)this.GetValue(BadgeForegroundProperty);
            set => this.SetValue(BadgeBackgroundProperty, value);
        }

        /// <summary>
        /// Gets or sets the count.
        /// </summary>
        /// <value>
        /// The count.
        /// </value>
        public int Count {
            get => (int)this.GetValue(CountProperty);
            set => this.SetValue(CountProperty, value);
        }

        public string CountDisplay {
            get { int count = Count; if (count > 99) return MANY_RECORDS_DISPLAY; else return count.ToString(); }
        }

        public bool IsShowBadge {
            get => Count > 0;
        }
        #endregion Properties
    }
}
