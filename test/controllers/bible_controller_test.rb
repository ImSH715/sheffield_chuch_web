require "test_helper"

class BibleControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get bible_url
    assert_redirected_to new_user_session_url
  end
end
