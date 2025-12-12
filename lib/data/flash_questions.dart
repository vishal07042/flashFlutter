class FlashQuestion {
  final String url;
  final String title;
  final List<String> lines;

  FlashQuestion({required this.url, required this.title, required this.lines});
}

List<FlashQuestion> flashQuestions = [
  // 1. Climbing Stairs
  FlashQuestion(
      url: "https://leetcode.com/problems/climbing-stairs/",
      title: "Climbing Stairs",
      lines: [
        "if (n <= 2) return n;",
        "let prev2 = 1, prev1 = 2;",
        "for (let i = 3; i <= n; i++) {",
        "    const curr = prev1 + prev2;",
        "    prev2 = prev1;",
        "    prev1 = curr;",
        "}",
        "return prev1;"
      ]
  ),
  
  // 2. House Robber
  FlashQuestion(
      url: "https://leetcode.com/problems/house-robber/",
      title: "House Robber",
      lines: [
        "if (nums.length === 0) return 0;",
        "let prev2 = 0, prev1 = 0;",
        "for (const num of nums) {",
        "    const curr = Math.max(prev1, prev2 + num);",
        "    prev2 = prev1;",
        "    prev1 = curr;",
        "}",
        "return prev1;"
      ]
  ),
  
  // 3. Coin Change
  FlashQuestion(
      url: "https://leetcode.com/problems/coin-change/",
      title: "Coin Change",
      lines: [
        "const dp = Array(amount + 1).fill(Infinity);",
        "dp[0] = 0;",
        "for (let i = 1; i <= amount; i++) {",
        "    for (const coin of coins) {",
        "        if (coin <= i) {",
        "            dp[i] = Math.min(dp[i], dp[i - coin] + 1);",
        "        }",
        "    }",
        "}",
        "return dp[amount] === Infinity ? -1 : dp[amount];"
      ]
  ),
  
  // 4. Longest Increasing Subsequence
  FlashQuestion(
      url: "https://leetcode.com/problems/longest-increasing-subsequence/",
      title: "Longest Increasing Subsequence",
      lines: [
        "const dp = Array(nums.length).fill(1);",
        "for (let i = 1; i < nums.length; i++) {",
        "    for (let j = 0; j < i; j++) {",
        "        if (nums[j] < nums[i]) {",
        "            dp[i] = Math.max(dp[i], dp[j] + 1);",
        "        }",
        "    }",
        "}",
        "return Math.max(...dp);"
      ]
  ),
  
  // 5. Maximum Subarray (Kadane's Algorithm)
  FlashQuestion(
      url: "https://leetcode.com/problems/maximum-subarray/",
      title: "Maximum Subarray",
      lines: [
        "let maxSoFar = nums[0];",
        "let maxEndingHere = nums[0];",
        "for (let i = 1; i < nums.length; i++) {",
        "    maxEndingHere = Math.max(nums[i], maxEndingHere + nums[i]);",
        "    maxSoFar = Math.max(maxSoFar, maxEndingHere);",
        "}",
        "return maxSoFar;"
      ]
  ),
  
  // 6. Unique Paths
  FlashQuestion(
      url: "https://leetcode.com/problems/unique-paths/",
      title: "Unique Paths",
      lines: [
        "const dp = Array(m).fill(0).map(() => Array(n).fill(1));",
        "for (let i = 1; i < m; i++) {",
        "    for (let j = 1; j < n; j++) {",
        "        dp[i][j] = dp[i-1][j] + dp[i][j-1];",
        "    }",
        "}",
        "return dp[m-1][n-1];"
      ]
  ),
  
  // 7. Longest Common Subsequence
  FlashQuestion(
      url: "https://leetcode.com/problems/longest-common-subsequence/",
      title: "Longest Common Subsequence",
      lines: [
        "const m = text1.length, n = text2.length;",
        "const dp = Array(m + 1).fill(0).map(() => Array(n + 1).fill(0));",
        "for (let i = 1; i <= m; i++) {",
        "    for (let j = 1; j <= n; j++) {",
        "        if (text1[i-1] === text2[j-1]) {",
        "            dp[i][j] = dp[i-1][j-1] + 1;",
        "        } else {",
        "            dp[i][j] = Math.max(dp[i-1][j], dp[i][j-1]);",
        "        }",
        "    }",
        "}",
        "return dp[m][n];"
      ]
  ),
  
  // 8. Edit Distance
  FlashQuestion(
      url: "https://leetcode.com/problems/edit-distance/",
      title: "Edit Distance",
      lines: [
        "const m = word1.length, n = word2.length;",
        "const dp = Array(m + 1).fill(0).map(() => Array(n + 1).fill(0));",
        "for (let i = 0; i <= m; i++) dp[i][0] = i;",
        "for (let j = 0; j <= n; j++) dp[0][j] = j;",
        "for (let i = 1; i <= m; i++) {",
        "    for (let j = 1; j <= n; j++) {",
        "        if (word1[i-1] === word2[j-1]) {",
        "            dp[i][j] = dp[i-1][j-1];",
        "        } else {",
        "            dp[i][j] = 1 + Math.min(dp[i-1][j], dp[i][j-1], dp[i-1][j-1]);",
        "        }",
        "    }",
        "}",
        "return dp[m][n];"
      ]
  ),
  
  // 9. Partition Equal Subset Sum
  FlashQuestion(
      url: "https://leetcode.com/problems/partition-equal-subset-sum/",
      title: "Partition Equal Subset Sum",
      lines: [
        "const sum = nums.reduce((a, b) => a + b, 0);",
        "if (sum % 2 !== 0) return false;",
        "const target = sum / 2;",
        "const dp = Array(target + 1).fill(false);",
        "dp[0] = true;",
        "for (const num of nums) {",
        "    for (let i = target; i >= num; i--) {",
        "        dp[i] = dp[i] || dp[i - num];",
        "    }",
        "}",
        "return dp[target];"
      ]
  ),
  
  // 10. Word Break
  FlashQuestion(
      url: "https://leetcode.com/problems/word-break/",
      title: "Word Break",
      lines: [
        "const dp = Array(s.length + 1).fill(false);",
        "dp[0] = true;",
        "const wordSet = new Set(wordDict);",
        "for (let i = 1; i <= s.length; i++) {",
        "    for (let j = 0; j < i; j++) {",
        "        if (dp[j] && wordSet.has(s.substring(j, i))) {",
        "            dp[i] = true;",
        "            break;",
        "        }",
        "    }",
        "}",
        "return dp[s.length];"
      ]
  ),
  
  // 11. Decode Ways
  FlashQuestion(
      url: "https://leetcode.com/problems/decode-ways/",
      title: "Decode Ways",
      lines: [
        "if (s[0] === '0') return 0;",
        "const n = s.length;",
        "let prev2 = 1, prev1 = 1;",
        "for (let i = 1; i < n; i++) {",
        "    let curr = 0;",
        "    if (s[i] !== '0') curr += prev1;",
        "    const twoDigit = parseInt(s.substring(i-1, i+1));",
        "    if (twoDigit >= 10 && twoDigit <= 26) curr += prev2;",
        "    prev2 = prev1;",
        "    prev1 = curr;",
        "}",
        "return prev1;"
      ]
  ),
  
  // 12. Jump Game
  FlashQuestion(
      url: "https://leetcode.com/problems/jump-game/",
      title: "Jump Game",
      lines: [
        "let maxReach = 0;",
        "for (let i = 0; i < nums.length; i++) {",
        "    if (i > maxReach) return false;",
        "    maxReach = Math.max(maxReach, i + nums[i]);",
        "    if (maxReach >= nums.length - 1) return true;",
        "}",
        "return true;"
      ]
  ),
  
  // 13. Jump Game II
  FlashQuestion(
      url: "https://leetcode.com/problems/jump-game-ii/",
      title: "Jump Game II",
      lines: [
        "let jumps = 0, currentEnd = 0, farthest = 0;",
        "for (let i = 0; i < nums.length - 1; i++) {",
        "    farthest = Math.max(farthest, i + nums[i]);",
        "    if (i === currentEnd) {",
        "        jumps++;",
        "        currentEnd = farthest;",
        "    }",
        "}",
        "return jumps;"
      ]
  ),
  
  // 14. Minimum Path Sum
  FlashQuestion(
      url: "https://leetcode.com/problems/minimum-path-sum/",
      title: "Minimum Path Sum",
      lines: [
        "const m = grid.length, n = grid[0].length;",
        "const dp = Array(m).fill(0).map(() => Array(n).fill(0));",
        "dp[0][0] = grid[0][0];",
        "for (let i = 1; i < m; i++) dp[i][0] = dp[i-1][0] + grid[i][0];",
        "for (let j = 1; j < n; j++) dp[0][j] = dp[0][j-1] + grid[0][j];",
        "for (let i = 1; i < m; i++) {",
        "    for (let j = 1; j < n; j++) {",
        "        dp[i][j] = grid[i][j] + Math.min(dp[i-1][j], dp[i][j-1]);",
        "    }",
        "}",
        "return dp[m-1][n-1];"
      ]
  ),
  
  // 15. Target Sum
  FlashQuestion(
      url: "https://leetcode.com/problems/target-sum/",
      title: "Target Sum",
      lines: [
        "const sum = nums.reduce((a, b) => a + b, 0);",
        "if ((sum + target) % 2 !== 0 || sum < Math.abs(target)) return 0;",
        "const subset = (sum + target) / 2;",
        "const dp = Array(subset + 1).fill(0);",
        "dp[0] = 1;",
        "for (const num of nums) {",
        "    for (let i = subset; i >= num; i--) {",
        "        dp[i] += dp[i - num];",
        "    }",
        "}",
        "return dp[subset];"
      ]
  ),
  
  // 16. Best Time to Buy and Sell Stock
  FlashQuestion(
      url: "https://leetcode.com/problems/best-time-to-buy-and-sell-stock/",
      title: "Best Time to Buy and Sell Stock",
      lines: [
        "let minPrice = Infinity;",
        "let maxProfit = 0;",
        "for (const price of prices) {",
        "    minPrice = Math.min(minPrice, price);",
        "    maxProfit = Math.max(maxProfit, price - minPrice);",
        "}",
        "return maxProfit;"
      ]
  ),
  
  // 17. Best Time to Buy and Sell Stock II
  FlashQuestion(
      url: "https://leetcode.com/problems/best-time-to-buy-and-sell-stock-ii/",
      title: "Best Time to Buy and Sell Stock II",
      lines: [
        "let profit = 0;",
        "for (let i = 1; i < prices.length; i++) {",
        "    if (prices[i] > prices[i-1]) {",
        "        profit += prices[i] - prices[i-1];",
        "    }",
        "}",
        "return profit;"
      ]
  ),
  
  // 18. Longest Palindromic Substring
  FlashQuestion(
      url: "https://leetcode.com/problems/longest-palindromic-substring/",
      title: "Longest Palindromic Substring",
      lines: [
        "let start = 0, maxLen = 1;",
        "const expandAroundCenter = (left, right) => {",
        "    while (left >= 0 && right < s.length && s[left] === s[right]) {",
        "        if (right - left + 1 > maxLen) {",
        "            start = left;",
        "            maxLen = right - left + 1;",
        "        }",
        "        left--;",
        "        right++;",
        "    }",
        "};",
        "for (let i = 0; i < s.length; i++) {",
        "    expandAroundCenter(i, i);",
        "    expandAroundCenter(i, i + 1);",
        "}",
        "return s.substring(start, start + maxLen);"
      ]
  ),
  
  // 19. Palindromic Substrings
  FlashQuestion(
      url: "https://leetcode.com/problems/palindromic-substrings/",
      title: "Palindromic Substrings",
      lines: [
        "let count = 0;",
        "const expandAroundCenter = (left, right) => {",
        "    while (left >= 0 && right < s.length && s[left] === s[right]) {",
        "        count++;",
        "        left--;",
        "        right++;",
        "    }",
        "};",
        "for (let i = 0; i < s.length; i++) {",
        "    expandAroundCenter(i, i);",
        "    expandAroundCenter(i, i + 1);",
        "}",
        "return count;"
      ]
  ),
  
  // 20. Longest Palindromic Subsequence
  FlashQuestion(
      url: "https://leetcode.com/problems/longest-palindromic-subsequence/",
      title: "Longest Palindromic Subsequence",
      lines: [
        "const n = s.length;",
        "const dp = Array(n).fill(0).map(() => Array(n).fill(0));",
        "for (let i = 0; i < n; i++) dp[i][i] = 1;",
        "for (let len = 2; len <= n; len++) {",
        "    for (let i = 0; i < n - len + 1; i++) {",
        "        const j = i + len - 1;",
        "        if (s[i] === s[j]) {",
        "            dp[i][j] = dp[i+1][j-1] + 2;",
        "        } else {",
        "            dp[i][j] = Math.max(dp[i+1][j], dp[i][j-1]);",
        "        }",
        "    }",
        "}",
        "return dp[0][n-1];"
      ]
  ),
  
  // 21. House Robber II
  FlashQuestion(
      url: "https://leetcode.com/problems/house-robber-ii/",
      title: "House Robber II",
      lines: [
        "if (nums.length === 1) return nums[0];",
        "const robLinear = (arr) => {",
        "    let prev2 = 0, prev1 = 0;",
        "    for (const num of arr) {",
        "        const curr = Math.max(prev1, prev2 + num);",
        "        prev2 = prev1;",
        "        prev1 = curr;",
        "    }",
        "    return prev1;",
        "};",
        "return Math.max(",
        "    robLinear(nums.slice(0, -1)),",
        "    robLinear(nums.slice(1))",
        ");"
      ]
  ),
  
  // 22. 0/1 Knapsack (Classic)
  FlashQuestion(
      url: "https://www.geeksforgeeks.org/0-1-knapsack-problem-dp-10/",
      title: "0/1 Knapsack",
      lines: [
        "const dp = Array(capacity + 1).fill(0);",
        "for (let i = 0; i < weights.length; i++) {",
        "    for (let w = capacity; w >= weights[i]; w--) {",
        "        dp[w] = Math.max(",
        "            dp[w],",
        "            values[i] + dp[w - weights[i]]",
        "        );",
        "    }",
        "}",
        "return dp[capacity];"
      ]
  ),
  
  // 23. Coin Change 2
  FlashQuestion(
      url: "https://leetcode.com/problems/coin-change-2/",
      title: "Coin Change 2",
      lines: [
        "const dp = Array(amount + 1).fill(0);",
        "dp[0] = 1;",
        "for (const coin of coins) {",
        "    for (let i = coin; i <= amount; i++) {",
        "        dp[i] += dp[i - coin];",
        "    }",
        "}",
        "return dp[amount];"
      ]
  ),
  
  // 24. Perfect Squares
  FlashQuestion(
      url: "https://leetcode.com/problems/perfect-squares/",
      title: "Perfect Squares",
      lines: [
        "const dp = Array(n + 1).fill(Infinity);",
        "dp[0] = 0;",
        "for (let i = 1; i <= n; i++) {",
        "    for (let j = 1; j * j <= i; j++) {",
        "        dp[i] = Math.min(dp[i], dp[i - j * j] + 1);",
        "    }",
        "}",
        "return dp[n];"
      ]
  ),
  
  // 25. Triangle
  FlashQuestion(
      url: "https://leetcode.com/problems/triangle/",
      title: "Triangle",
      lines: [
        "const n = triangle.length;",
        "const dp = [...triangle[n-1]];",
        "for (let i = n - 2; i >= 0; i--) {",
        "    for (let j = 0; j <= i; j++) {",
        "        dp[j] = triangle[i][j] + Math.min(dp[j], dp[j+1]);",
        "    }",
        "}",
        "return dp[0];"
      ]
  )
];