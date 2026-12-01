require ["fileinto", "mailbox"];

if anyof (
  header :is "X-Spam" "Yes",
  header :is "X-Spam-Flag" "YES",
  header :contains "X-Spam-Status" "Yes",
  header :contains "Subject" "[SPAM]"
) {
  fileinto :create "Junk";
  stop;
}
