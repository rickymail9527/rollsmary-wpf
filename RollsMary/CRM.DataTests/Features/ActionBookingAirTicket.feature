
Feature: ActionBookingAirTicket
	


Background:
    Given setup db instance for ActionBookingAirTicket

@ActionBookingAirTicket
Scenario: Test ActionBookingAirTicket
	Given Load DropDown Data for ActionBookingAirTicket
    And Set AgentCode 'AA1' for ActionBookingAirTicket
    And Set BookingDetailObject for ActionBookingAirTicket
    And Set BookingAirDatailObject for ActionBookingAirTicket
	And Set TicketCollectionDetailObject
	When I press save ActionBookingAirTicket
	Then the result of ActionBookingAirTicket should return Booking Id
	Given add voucher for ActionBookingAirTicket
	And add task sheet for ActionBookingAirTicket
	And add passengers for ActionBookingAirTicket
	Then I press save ActionBookingAirTicket again
	When I cancel the booking of ActionBookingAirTicket
	Then I press save ActionBookingAirTicket for canceling