using CRM.Booking.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;

namespace CRM.Booking.ItemsFilter {
    public class OptionLstFilter : IItemsFilter {
        public IEnumerable Fitted(IEnumerable itemsSource, string text) {
            var list = itemsSource as IEnumerable<Option>;
            if (itemsSource != null && list == null)
                throw new Exception($"{itemsSource.GetType()} can't implicit to {typeof(IEnumerable<Option>)}");

            var lst = string.IsNullOrWhiteSpace(text) ? itemsSource : list?.Where(item => item.Title.ToUpper().Contains(text.ToUpper()) || item.Key.ToUpper().Contains(text.ToUpper()));

            return lst;
        }
    }
}
