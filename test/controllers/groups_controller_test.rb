require "test_helper"

class GroupsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get groups_url
    assert_redirected_to new_user_session_url
  end
end
