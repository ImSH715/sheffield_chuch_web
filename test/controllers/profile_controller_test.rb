require "test_helper"

class ProfileControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get profile_url
    assert_redirected_to new_user_session_url
  end
end
