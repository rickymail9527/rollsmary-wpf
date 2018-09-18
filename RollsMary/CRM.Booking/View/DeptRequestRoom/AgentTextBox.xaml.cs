using CRM.Booking.BookingService;
using CRM.Booking.Service;
using System;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Documents;
using System.Windows.Input;

namespace CRM.Booking.View.DeptRequestRoom {
    [TemplatePart(Name = "PART_ContentHost", Type = typeof(TextBox))]
    [TemplatePart(Name = "PART_SearchButton", Type = typeof(Button))]
    public class AgentTextBox : Control, ICommandSource {
        private static IBookingRepository __repositoty;

        private Button __searchButton = null;
        private TextBox __contentHost = null;
        private Hyperlink __hyperlink = null;

        public static readonly DependencyProperty IsReadOnlyProperty = DependencyProperty.Register("IsReadOnly", typeof(bool), typeof(AgentTextBox));
        public bool IsReadOnly {
            get { return (bool)this.GetValue(IsReadOnlyProperty); }
            set { this.SetValue(IsReadOnlyProperty, value); }
        }

        public static readonly DependencyProperty AgentCodeProperty = DependencyProperty.Register("AgentCode", typeof(string), typeof(AgentTextBox), new FrameworkPropertyMetadata { BindsTwoWayByDefault = true });
        public string AgentCode {
            get { return (string)this.GetValue(AgentCodeProperty); }
            set { this.SetValue(AgentCodeProperty, value); }
        }

        public static readonly DependencyProperty AgentCodeInProperty = DependencyProperty.Register("AgentCodeIn", typeof(string), typeof(AgentTextBox), new FrameworkPropertyMetadata { BindsTwoWayByDefault = true });
        public string AgentCodeIn {
            get { return (string)this.GetValue(AgentCodeInProperty); }
            set { this.SetValue(AgentCodeInProperty, value); }
        }

        public static readonly DependencyProperty AgentDisplayProperty = DependencyProperty.Register("AgentDisplay", typeof(string), typeof(AgentTextBox), new FrameworkPropertyMetadata { BindsTwoWayByDefault = false });
        public string AgentDisplay {
            get { return (string)this.GetValue(AgentDisplayProperty); }
            set { this.SetValue(AgentDisplayProperty, value); }
        }

        public static readonly DependencyProperty AgentCNameProperty = DependencyProperty.Register("AgentCName", typeof(string), typeof(AgentTextBox), new FrameworkPropertyMetadata { BindsTwoWayByDefault = true });
        public string AgentCName {
            get { return (string)this.GetValue(AgentCNameProperty); }
            set { this.SetValue(AgentCNameProperty, value); }
        }

        public static readonly DependencyProperty AgentENameProperty = DependencyProperty.Register("AgentEName", typeof(string), typeof(AgentTextBox), new FrameworkPropertyMetadata { BindsTwoWayByDefault = true });
        public string AgentEName {
            get { return (string)this.GetValue(AgentENameProperty); }
            set { this.SetValue(AgentENameProperty, value); }
        }

        public static readonly DependencyProperty AgentIdentityProperty = DependencyProperty.Register("AgentIdentity", typeof(string), typeof(AgentTextBox), new FrameworkPropertyMetadata { BindsTwoWayByDefault = true });
        public string AgentIdentity {
            get { return (string)this.GetValue(AgentIdentityProperty); }
            set { this.SetValue(AgentIdentityProperty, value); }
        }

        public static readonly DependencyProperty IsHyperlinkProperty = DependencyProperty.Register("IsHyperlink", typeof(bool), typeof(AgentTextBox), new FrameworkPropertyMetadata { BindsTwoWayByDefault = true });
        public bool IsHyperlink {
            get { return (bool)this.GetValue(IsHyperlinkProperty); }
            set { this.SetValue(IsHyperlinkProperty, value); }
        }

        public static readonly DependencyProperty CommandProperty = DependencyProperty.Register("Command", typeof(ICommand), typeof(AgentTextBox));
        public ICommand Command {
            get { return (ICommand)this.GetValue(CommandProperty); }
            set { this.SetValue(CommandProperty, value); }
        }

        public static readonly DependencyProperty CommandParameterProperty = DependencyProperty.Register("CommandParameter", typeof(object), typeof(AgentTextBox));
        public object CommandParameter {
            get { return this.GetValue(CommandParameterProperty); }
            set { this.SetValue(CommandParameterProperty, value); }
        }

        public IInputElement CommandTarget {
            get { throw new NotImplementedException(); }
        }

        public event RoutedEventHandler Click {
            add { this.AddHandler(ClickEvent, value); }
            remove { this.RemoveHandler(ClickEvent, value); }
        }
        public static readonly RoutedEvent ClickEvent = EventManager.RegisterRoutedEvent("Click", RoutingStrategy.Direct, typeof(RoutedEventHandler), typeof(AgentTextBox));

        static AgentTextBox() {
            DefaultStyleKeyProperty.OverrideMetadata(typeof(AgentTextBox), new FrameworkPropertyMetadata(typeof(AgentTextBox)));

            __repositoty = new BookingRepository();
        }

        public override void OnApplyTemplate() {
            base.OnApplyTemplate();

            this.__searchButton = this.GetTemplateChild("PART_SearchButton") as Button;
            this.__contentHost = this.GetTemplateChild("PART_ContentHost") as TextBox;
            this.__hyperlink = this.GetTemplateChild("PATH_Hyperlink") as Hyperlink;

            if (this.__searchButton != null) {
                this.__searchButton.Click += (sender, e) => {
                    this.GetAgentIdentity(this.AgentCode, () => {
                        if (this.__contentHost != null)
                            this.__contentHost.SelectionStart = this.__contentHost.Text.Length;
                    });
                };
            }

            // 用一個臨時變量保存上一次Search的AgentCode，防止Usr按了Enter后，LostFocus再去Seach一次
            if (this.__contentHost != null) {
                string _oldAgentCode = null;
                this.__contentHost.LostFocus += (sender, e) => {
                    if (_oldAgentCode != this.AgentCode) {
                        _oldAgentCode = this.AgentCode;
                        this.GetAgentIdentity(this.AgentCode, () => {
                            this.__contentHost.SelectionStart = this.__contentHost.Text.Length;
                        });
                    }
                };
                this.__contentHost.KeyUp += (sender, e) => {
                    if (_oldAgentCode != this.AgentCode && e.Key == Key.Enter) {
                        _oldAgentCode = this.AgentCode;
                        this.GetAgentIdentity(this.AgentCode, () => {
                            this.__contentHost.SelectionStart = this.__contentHost.Text.Length;
                        });
                    }
                };
            }

            if (this.__hyperlink != null) {
                this.__hyperlink.Click += (semder, e) => this.RaiseEvent(new RoutedEventArgs(ClickEvent, this));
            }
        }

        public async void GetAgentIdentity(string inputText, Action callback) {
            var agentData = await Task.Run(() => this.LoadAgentIdentity(inputText));
            this.AgentCode = agentData?.wAgentCode_Display;
            this.AgentCodeIn = agentData?.wAgentCodeIn;
            this.AgentDisplay = agentData?.wAgentCode_Display;
            this.AgentCName = agentData?.wCName;
            this.AgentEName = agentData?.wEName;
            this.AgentIdentity = agentData?.wAgentCodeIn == null ? null : agentData?.wAgentIdentity;
            callback?.Invoke();
        }

        private GetAgentIdentityResult LoadAgentIdentity(string pAgentCode) {
            try {
                var _rt = new GetAgentIdentityRt { pAgentCode = pAgentCode };
                return string.IsNullOrWhiteSpace(pAgentCode) ? null : __repositoty.GetAgentIdentity(_rt)?.wLst?.FirstOrDefault();
            } catch {
                return null;
            }
        }
    }
}
