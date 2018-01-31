@ActionBookingAdditionalExpenses
Feature: ActionBookingAdditionalExpenses
	In order to avoid silly mistakes
	As a math idiot
	I want to be told the sum of two numbers



Background:
    Given setup db instance for ActionBookingAdditionalExpenses

Scenario: Test ActionBookingAdditionalExpenses
	Given Load DropDown Data
    And Set AgentCode 'AA1'
    And Set BookingDetailObject
    And Set AdditionalExpensesDetails
    And Set VoucherList
	When I press save
	Then the result should return Booking Id
	Given load voucher list for adding
	And add task sheet for booking
	Then I press save again
	Given load record by booking id for unqualify
	And set Unqualified record
	When I unquilifed the booking
	Then the result of unquilify should be OK
