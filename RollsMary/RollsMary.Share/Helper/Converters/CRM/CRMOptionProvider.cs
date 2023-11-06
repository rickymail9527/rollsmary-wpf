using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using WpfControls.Editors;

namespace RollsMary.Share.Helper.Converters.CRM {
    public sealed class CRMOptionProvider : Freezable, ISuggestionProvider {
        public IEnumerable<Option> OptionLst {
            get { return (IEnumerable<Option>)this.GetValue(OptionLstProperty); }
            set { this.SetValue(OptionLstProperty, value); }
        }
        public static readonly DependencyProperty OptionLstProperty = DependencyProperty.Register("OptionLst", typeof(IEnumerable<Option>), typeof(CRMOptionConverter));

        public OptionType OptionType { get; set; }

        public StringComparison ComparisonType { get; set; }

        public CRMOptionProvider() {
            this.OptionType = OptionType.Title;
            this.ComparisonType = StringComparison.OrdinalIgnoreCase;
        }

        protected override Freezable CreateInstanceCore() {
            return this;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return this.OptionLst;

            Func<Option, bool> _predicate = null;

            switch (this.OptionType) {
                case OptionType.Key:
                    _predicate = op => op.Key.IndexOf(filter, this.ComparisonType) >= 0;
                    break;
                case OptionType.Title:
                    _predicate = op => op.Title.IndexOf(filter, this.ComparisonType) >= 0;
                    break;
                case OptionType.KeyOrTitle:
                    _predicate = op => op.Key.IndexOf(filter, this.ComparisonType) >= 0 || op.Title.IndexOf(filter, this.ComparisonType) >= 0;
                    break;
                default:
                    _predicate = op => false;
                    break;
            }

            return this.OptionLst?.Where(op => _predicate(op)).ToList();
        }
    }

    public enum OptionType {
        Key,
        Title,
        KeyOrTitle
    }
}
