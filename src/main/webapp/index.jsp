<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="java.util.ArrayList"%>
<%@page import="com.addr.Address"%>
<%@page import="com.addr.AddressDAO"%>
<%
request.setCharacterEncoding("utf-8");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Address Book</title>
<link
	href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css"
	rel="stylesheet">
<script
	src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-4.0.0.min.js"></script>
<style>
@import
	url('https://fonts.googleapis.com/css2?family=Do+Hyeon&family=Gowun+Dodum&display=swap')
	;

body {
	font-family: 'Gowun Dodum', sans-serif;
}

button {
	border: 1px solid black;
}

input[type="text"] {
	border: 1px solid black;
	outline-style: none;
}
</style>

<script>
	// 1. [전역 함수 정의] onclick 이벤트나 다른 함수에서 직접 호출하는 함수들 (Global Scope)

	// 상세보기 함수[cite: 1]
	function detailView(num) {
		console.log("detailView 호출 num:", num);
		$
				.ajax({
					type : "get",
					url : "detailPro.jsp",
					data : {
						"num" : num
					},
					success : function(resp) {
						const data = (typeof resp === "string") ? JSON
								.parse(resp) : resp;

						let str = "";
						str += '<table class="table table-hover">';
						str += '  <thead>';
						str += '    <tr>';
						str += '      <th colspan="2" style="background-color: rgb(240, 240, 240); height: 40px; position: relative;">';
						str += '        <div style="width: 100%; height: 100%; position: relative;">';
						str += '          <div style="display: inline-block; position: absolute; left: 0; top: 0;">';
						str += '            <span style="color: rgb(240, 40, 40)">●</span> ';
						str += '            <span style="color: rgb(240, 150, 0)">●</span> ';
						str += '            <span style="color: rgb(20, 240, 20)">●</span>';
						str += '          </div>';
						str += '          <div style="display: inline-block; position: absolute; left: 100px; top: 0;">[ 상세보기 ]</div>';
						str += '          <div style="display: inline-block; position: absolute; right: 0; top: 0;">_&nbsp;&nbsp;□&nbsp;&nbsp;X&nbsp;</div>';
						str += '        </div>';
						str += '      </th>';
						str += '    </tr>';
						str += '  </thead>';
						str += '  <tbody style="border: 1px solid rgb(240, 240, 240)">';
						str += '    <tr>';
						str += '      <td>번호</td>';
						str += '      <td><input type="text" name="num" value="' + data.num + '" readonly="readonly" style="background-color: lightgray;"></td>';
						str += '    </tr>';
						str += '    <tr>';
						str += '      <td>이름</td>';
						str += '      <td><input type="text" name="name" value="' + data.name + '"></td>';
						str += '    </tr>';
						str += '    <tr>';
						str += '      <td>우편번호</td>';
						str += '      <td>';
						str += '        <input type="text" name="zipcode" id="detail_zipcode" size="13" value="' + data.zipcode + '" readonly="readonly">';
						str += '        <button type="button" onclick="zipFinder()">검색</button>';
						str += '      </td>';
						str += '    </tr>';
						str += '    <tr>';
						str += '      <td>주소</td>';
						str += '      <td><input type="text" name="addr" id="detail_addr" value="' + data.addr + '" readonly="readonly"></td>';
						str += '    </tr>';
						str += '    <tr>';
						str += '      <td>전화번호</td>';
						str += '      <td><input type="text" name="tel" value="' + data.tel + '"></td>';
						str += '    </tr>';
						str += '    <tr>';
						str += '      <td colspan="2" align="right">';
						str += '        <button type="submit">수정</button>';
						str += '        <button type="reset">취소</button>';
						str += '        <button type="button" onclick="del('
								+ data.num + ')">삭제</button>';
						str += '        <button type="button" onclick="goHomeTab()">전체 리스트</button>';
						str += '      </td>';
						str += '    </tr>';
						str += '  </tbody>';
						str += '</table>';

						// HTML 렌더링
						$("#detailArea").html(str);

						// 상세보기 탭 전환
						const detailTabEl = document
								.querySelector('#list-detail-list');
						const detailTab = bootstrap.Tab
								.getOrCreateInstance(detailTabEl);
						detailTab.show();
					},
					error : function(e) {
						alert("error : " + e);
					}
				});
	}

	// 홈 탭으로 이동하는 공통 함수
	function goHomeTab() {
		const homeTabEl = document.querySelector('#list-home-list');
		const homeTab = bootstrap.Tab.getOrCreateInstance(homeTabEl);
		homeTab.show();
	}

	// 삭제 함수 정의
	function del(num) {
		if (confirm("정말 삭제하시겠습니까?")) {
			// 삭제 로직 작성 (예: ajax로 deletePro.jsp 호출 등)
			alert("삭제 기능 구현 필요");
			// 홈 탭 전환 및 리스트 새로고침
			goHomeTab();
			search();
		}
	}

	// 우편번호 검색 트리거 함수
	function zipFinder() {
		alert("우편번호 검색 버튼이 클릭되었습니다.");
	}

	// 2. [DOM Ready 이벤트 바인딩 통합]
	$(document).ready(
			function() {

				// 우편번호 검색 (동 이름 입력 후 검색)
				const sendIt = function() {
					if ($("#dong").val() == "") {
						alert("동이름을 입력하세요");
						return false;
					}

					$.getJSON("zipProcess.jsp", {
						"dong" : $("#dong").val()
					}, function(resp) {
						let str = "";
						$.each(resp, function(key, val) {
							str += "<tr>"
							str += "<td>" + val.zipcode + "</td>"
							str += "<td>" + val.sido + "</td>"
							str += "<td>" + val.gugun + "</td>"
							str += "<td>" + val.dong + "</td>"
							str += "<td>" + val.bunji + "</td>"
							str += "</tr>"
						});
						$("#zipcodeResult").html(str);
					});
				};

				$("#send").click(function() {
					sendIt();
				});

				$("#dong").keydown(function(e) {
					if (e.key == 'Enter') {
						e.preventDefault(); // Form Submit 방지
						sendIt();
					}
				});

				// 우편번호 검색 결과 행(tr) 클릭 시 등록 폼에 자동 입력
				$("#zipcodeResult").on(
						"click",
						"tr",
						function() {
							let address = $("td:eq(1)", this).text() + " "
									+ $("td:eq(2)", this).text() + " "
									+ $("td:eq(3)", this).text() + " "
									+ $("td:eq(4)", this).text();

							// 등록 폼 내 입력란 적용
							$("#insertForm #zipcode").val(
									$("td:eq(0)", this).text());
							$("#insertForm #addr").val(address);
							$("#zipcodeResult").html("");
						});

				// 주소록 신규 등록
				const insert = function() {
					$.ajax({
						type : "get",
						url : "insertPro.jsp",
						data : $('#insertForm').serialize(),
						success : function(resp) {
							alert("등록되었습니다.");
							$("#insertForm")[0].reset();
							$("#zipcodeResult").html("");

							// 홈 탭 전환 및 리스트 새로고침
							goHomeTab();
							search();
						},
						error : function(e) {
							alert("error : " + e);
						}
					});
				};

				// 목록 검색 및 자동 전체 목록 불러오기
				const search = function() {
					$.ajax({
						type : "get",
						url : "searchProcess.jsp",
						data : {
							"field" : $("#field").val(),
							"word" : $("#word").val()
						},
						success : function(resp) {
							const d = (typeof resp === "string") ? JSON
									.parse(resp) : resp;
							let str = "";
							$.each(d.jarrObj, function(key, val) {
								str += "<tr>"
								str += "<td>" + val.num + "</td>"
								str += "<td><a href='javascript:detailView("
										+ val.num + ")'>" + val.name
										+ "</a></td>"
								str += "<td>" + val.zipcode + "</td>"
								str += "<td>" + val.addr + "</td>"
								str += "<td>" + val.tel + "</td>"
								str += "</tr>"
							});
							$("#list").html(str);
							$("#cnt").text(
									d.countObj ? d.countObj.count
											: d.jarrObj.length);
						},
						error : function(e) {
							alert("error : " + e);
						}
					});
				};

				$("#searchBtn").click(function() {
					search();
				});

				$("#insertBtn").click(function() {
					insert();
				});

				// 최초 로딩 시 전체 목록 조회
				search();
			});
</script>
</head>
<body>
	<div class="row m-2">
		<div class="col-2">
			<div class="list-group" id="list-tab" role="tablist">
				<a class="list-group-item list-group-item-action active"
					id="list-home-list" data-bs-toggle="list" href="#list-home"
					role="tab" aria-controls="list-home">홈</a> <a
					class="list-group-item list-group-item-action"
					id="list-insert-list" data-bs-toggle="list" href="#list-insert"
					role="tab" aria-controls="list-insert">추가하기</a> <a
					class="list-group-item list-group-item-action"
					id="list-detail-list" data-bs-toggle="list" href="#list-detail"
					role="tab" aria-controls="list-detail">상세보기</a>
			</div>
		</div>
		<div class="col-10">
			<div class="tab-content" id="nav-tabContent">
				<!-- 홈 (목록) 탭 -->
				<div class="tab-pane fade show active" id="list-home"
					role="tabpanel" aria-labelledby="list-home-list">
					<div class="container mt-3">
						<table class="table table-hover">
							<thead>
								<tr>
									<th colspan="5"
										style="background-color: rgb(240, 240, 240); height: 40px; position: relative;">
										<div style="width: 100%; height: 100%; position: relative;">
											<div
												style="display: inline-block; position: absolute; left: 0; top: 0;">
												<span style="color: rgb(240, 40, 40)">●</span> <span
													style="color: rgb(240, 150, 0)">●</span> <span
													style="color: rgb(20, 240, 20)">●</span>
											</div>
											<div
												style="display: inline-block; position: absolute; left: 100px; top: 0;">
												[ 전체 리스트 <span id="cnt">0</span> ]
											</div>
											<div
												style="display: inline-block; position: absolute; right: 0; top: 0;">
												_&nbsp;&nbsp;□&nbsp;&nbsp;X&nbsp;</div>
										</div>
									</th>
								</tr>
								<tr style="border: 1px solid rgb(240, 240, 240)">
									<th>번호</th>
									<th>이름</th>
									<th>우편번호</th>
									<th>주소</th>
									<th>전화번호</th>
								</tr>
							</thead>
							<tbody style="border: 1px solid rgb(240, 240, 240)" id="list">
							</tbody>
						</table>
						<div style="text-align: right">
							<form id="sfrm" onsubmit="return false;">
								<select name="field" id="field">
									<option value="name">이름</option>
									<option value="tel">전화번호</option>
								</select> <input type="text" name="word" id="word" value=""> <input
									type="button" value="검색" id="searchBtn" />
							</form>
						</div>
					</div>
				</div>

				<!-- 추가하기 탭 -->
				<div class="tab-pane fade" id="list-insert" role="tabpanel"
					aria-labelledby="list-insert-list">
					<div class="container mt-3">
						<form id="insertForm" method="POST">
							<table class="table table-hover">
								<thead>
									<tr>
										<th colspan="2"
											style="background-color: rgb(240, 240, 240); height: 40px; position: relative;">
											<div style="width: 100%; height: 100%; position: relative;">
												<div
													style="display: inline-block; position: absolute; left: 0; top: 0;">
													<span style="color: rgb(240, 40, 40)">●</span> <span
														style="color: rgb(240, 150, 0)">●</span> <span
														style="color: rgb(20, 240, 20)">●</span>
												</div>
												<div
													style="display: inline-block; position: absolute; left: 100px; top: 0;">
													[ 주소록 등록하기 ]</div>
												<div
													style="display: inline-block; position: absolute; right: 0; top: 0;">
													_&nbsp;&nbsp;□&nbsp;&nbsp;X&nbsp;</div>
											</div>
										</th>
									</tr>
								</thead>
								<tbody style="border: 1px solid rgb(240, 240, 240)">
									<tr>
										<td>이름</td>
										<td><input type="text" name="name" id="name"></td>
									</tr>
									<tr>
										<td>우편번호</td>
										<td><input type="text" name="zipcode" id="zipcode"
											size="10" style="border: 1px solid lightgray"
											readonly="readonly"></td>
									</tr>
									<tr>
										<td colspan="2">
											<div class="container mt-3">
												<table class="table table-hover">
													<thead>
														<tr>
															<td colspan="5">동이름 입력 : <input type="text"
																name="dong" id="dong"> <input type="button"
																value="검색" id="send">
															</td>
														</tr>
													</thead>
													<tbody style="border: 1px solid rgb(240, 240, 240)"
														id="zipcodeResult">
													</tbody>
												</table>
											</div>
										</td>
									</tr>
									<tr>
										<td>주소</td>
										<td><input type="text" name="addr" id="addr" size="80"
											style="border: 1px solid lightgray"></td>
									</tr>
									<tr>
										<td>전화번호</td>
										<td><input type="text" name="tel" id="tel"></td>
									</tr>
									<tr>
										<td colspan="2" align="right">
											<button type="button" id="insertBtn">등록</button>
											<button type="reset">취소</button>
											<button type="button" onclick="goHomeTab()">전체 리스트</button>
										</td>
									</tr>
								</tbody>
							</table>
						</form>
					</div>
				</div>

				<!-- 상세보기 탭 -->
				<div class="tab-pane fade" id="list-detail" role="tabpanel"
					aria-labelledby="list-detail-list">
					<div id="detailArea"></div>
				</div>
			</div>
		</div>
	</div>
</body>
</html>